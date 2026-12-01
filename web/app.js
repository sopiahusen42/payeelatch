import * as ethers from './vendor/ethers-6.13.5.min.js';
import { CHAIN_ID, RPC_URL, EXPLORER, TOKEN, ZERO_ADDRESS, ZERO_HASH, parseAmount, formatAmount, parseExpiry, explainError, resolveId, readRecords, normalizeDeployment, invoiceStatus, paymentGates } from './core.js';
import { PAYEELATCH_ABI, TOKEN_ABI } from './abi.js';
import { readSnapshot, submitTransaction } from './client.js';

const $ = selector => document.querySelector(selector);
const $$ = selector => [...document.querySelectorAll(selector)];
const esc = value => String(value ?? '').replace(/[&<>"']/g, char => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char]);
const short = value => value ? `${value.slice(0, 6)}…${value.slice(-4)}` : '—';
const date = seconds => seconds && Number(seconds) > 0 ? new Date(Number(seconds) * 1000).toLocaleString(undefined, { month: 'short', day: 'numeric', year: 'numeric', hour: '2-digit', minute: '2-digit' }) : '—';
const duration = seconds => Number(seconds) >= 3600 ? `${Number(seconds) / 3600} hours` : `${Number(seconds)} seconds`;
const txNames = { registerSupplier: 'Register supplier', scheduleBeneficiary: 'Schedule beneficiary change', cancelBeneficiary: 'Cancel pending beneficiary', activateBeneficiary: 'Activate beneficiary', approveInvoice: 'Approve invoice', cancelInvoice: 'Cancel invoice', setSession: 'Grant operator session', revokeSession: 'Revoke operator session', withdraw: 'Withdraw treasury tokens', payInvoice: 'Pay approved invoice' };
const state = { config: null, snapshot: null, records: { suppliers: [], invoices: [] }, account: null, chain: null, selected: null, inspectOperator: null, busy: false, refreshing: false, trusted: false, pendingReview: null, transactions: [], refreshId: 0, watchKind: 'invoices', abi: PAYEELATCH_ABI };
const rpcRequest = new ethers.FetchRequest(RPC_URL);
rpcRequest.timeout = 14000;
const rpc = new ethers.JsonRpcProvider(rpcRequest, CHAIN_ID, { staticNetwork: true, batchMaxCount: 1, cacheTimeout: 0 });
const token = new ethers.Contract(TOKEN, TOKEN_ABI, rpc);
const initialInspector = $('#inspector-body').innerHTML;
let readContract = null;
let browserProvider = null;

function notice(message, info = false) {
  $('#notice').textContent = message;
  $('#notice').classList.toggle('info', info);
  $('#notice').hidden = !message;
}
function storageKey() { return `payeelatch:44005:${state.config?.address.toLowerCase() ?? 'unconfigured'}:records:v1`; }
function persist() {
  try { localStorage.setItem(storageKey(), JSON.stringify(state.records)); }
  catch { notice('Browser storage is unavailable. IDs remain in memory for this page only.', true); }
}
function loadRecords() {
  try { state.records = readRecords(localStorage.getItem(storageKey())); }
  catch { state.records = { suppliers: [], invoices: [] }; }
  for (const kind of ['suppliers', 'invoices']) {
    const seed = state.config?.[kind] ?? state.config?.records?.[kind] ?? [];
    if (!Array.isArray(seed)) continue;
    for (const record of seed) {
      try {
        const resolved = typeof record === 'string' ? resolveId(record, ethers.id) : resolveId(record.id ?? record.label, ethers.id);
        if (typeof record?.label === 'string') resolved.label = record.label.slice(0, 200);
        remember(kind, resolved, false);
      } catch (error) { notice(`Ignored an invalid configured ${kind} entry: ${explainError(error)}`); }
    }
  }
  persist();
}
function remember(kind, record, save = true) {
  const found = state.records[kind].find(item => item.id.toLowerCase() === record.id.toLowerCase());
  if (!found) state.records[kind].push(record);
  else if (found.label.startsWith('0x') && !record.label.startsWith('0x')) found.label = record.label;
  if (save) persist();
}
function recordLabel(kind, id) { return state.records[kind].find(r => r.id.toLowerCase() === String(id).toLowerCase())?.label ?? short(id); }
function chainNow() {
  if (!state.snapshot) return Math.floor(Date.now() / 1000);
  return state.snapshot.timestamp + Math.max(0, Math.floor((Date.now() - state.snapshot.fetchedAt) / 1000));
}
function fresh() { return state.trusted && !!state.snapshot && Date.now() - state.snapshot.fetchedAt < 60000; }
function isOwner() { return !!state.account && state.snapshot?.owner.toLowerCase() === state.account.toLowerCase(); }
function canWrite(ownerOnly = false) { return !!state.config && fresh() && !!state.account && state.chain === CHAIN_ID && !state.busy && (!ownerOnly || isOwner()); }
function sessionForAccount() { return state.snapshot?.operator?.toLowerCase() === state.account?.toLowerCase() ? state.snapshot?.session : null; }
function statusTone(status) {
  return status === 'Ready' || status === 'Paid' || status === 'Confirmed' ? 'success' : ['Beneficiary changed', 'Cancelled', 'Failed', 'Expired'].includes(status) ? 'danger' : ['Pending', 'Unverified', 'Not found'].includes(status) ? 'warning' : 'neutral';
}
function badge(status) { return `<span class="badge badge-${statusTone(status)}">${esc(status.toUpperCase())}</span>`; }
function addressValue(address) { return address && address !== ZERO_ADDRESS ? esc(address) : '—'; }

function renderHeader() {
  const snap = state.snapshot;
  $('#connect-wallet').textContent = state.account ? `${short(state.account)}${state.chain !== CHAIN_ID ? ' · Switch to Aevum' : ''}` : 'Connect wallet ↗';
  $('#owner-role').textContent = !state.account ? 'WALLET NOT CONNECTED' : !state.trusted ? 'OWNER UNVERIFIED' : isOwner() ? 'CONNECTED AS OWNER' : 'CONNECTED AS NON-OWNER';
  $('#owner-role').className = `badge badge-${isOwner() && state.trusted ? 'success' : 'neutral'}`;
  $('#treasury').textContent = formatAmount(snap?.balance);
  $('#treasury-note').textContent = snap ? `${state.trusted ? 'Verified' : 'Stale'} at block ${snap.block.toLocaleString()}` : 'No verified contract balance';
  $('#invoice-count').textContent = state.records.invoices.length ? String(state.records.invoices.length) : state.config && state.trusted ? '0' : '—';
  const loaded = snap ? Object.values(snap.invoices).filter(i => i.amount > 0n).length : 0;
  $('#invoice-count-note').textContent = snap ? `${loaded} found onchain · local watchlist only` : 'Only IDs in your local watchlist';
  $('#nav-count').textContent = state.records.invoices.length || '—';
  $('#queue-count').textContent = `${state.records.invoices.length} tracked`;
  const session = sessionForAccount();
  $('#session-remaining').textContent = session ? formatAmount(session.cap > session.spent ? session.cap - session.spent : 0n) : '—';
  $('#session-note').textContent = !state.account ? 'Connect to inspect your authority' : session ? `${session.active && session.expiresAt > BigInt(chainNow()) ? 'Active' : 'Inactive / expired'} · generation ${session.generation}` : 'No verified session for this wallet';
  $('#rotation-delay').textContent = snap ? duration(snap.delay) : 'not verified';
  $('#contract-owner').textContent = snap?.owner ?? 'Not verified';
  $('#funding-address').value = state.trusted ? state.config.address : 'No verified deployment';
  $('#copy-address').disabled = !state.trusted;
  const banner = $('#deployment-banner');
  banner.classList.toggle('verified', state.trusted);
  if (state.config && state.trusted) {
    $('#deployment-title').textContent = 'Contract verified on Aevum testnet';
    $('#deployment-detail').textContent = `${state.config.address} · block ${snap.block.toLocaleString()} · read-only RPC snapshot`;
    $('#deployment-badge').textContent = 'TESTNET LIVE';
    $('#deployment-badge').className = 'badge badge-success';
    $('.banner-symbol').textContent = '✓';
    $('#rpc-status').textContent = `RPC verified · block ${snap.block.toLocaleString()}`;
    $('#rpc-dot').classList.add('live');
  } else if (state.config) {
    $('#deployment-title').textContent = state.refreshing ? 'Verifying deployment…' : 'Deployment not verified';
    $('#deployment-detail').textContent = state.snapshot ? 'Last-known values are stale. All transaction actions are locked until a full refresh succeeds.' : 'The configured contract must pass network, bytecode, token and state checks before any action.';
    $('#deployment-badge').textContent = state.snapshot ? 'STALE DATA' : 'NOT VERIFIED';
    $('#deployment-badge').className = 'badge badge-warning';
    $('.banner-symbol').textContent = '!';
    $('#rpc-dot').classList.remove('live');
  } else {
    $('#deployment-title').textContent = 'No deployment configured';
    $('#deployment-detail').textContent = 'Waiting for web/deployment.json. Balances and activity stay empty until a contract is verified.';
    $('#deployment-badge').textContent = 'NOT LIVE';
    $('#deployment-badge').className = 'badge badge-neutral';
    $('.banner-symbol').textContent = '!';
    $('#rpc-dot').classList.remove('live');
  }
  for (const button of $$('[data-write]')) {
    button.disabled = !canWrite(button.hasAttribute('data-owner'));
    button.title = !state.config ? 'Configure a deployed contract first' : !state.account ? 'Connect your wallet first' : state.chain !== CHAIN_ID ? 'Switch your wallet to Aevum' : !fresh() ? 'Refresh verified state first' : button.hasAttribute('data-owner') && !isOwner() ? 'Only the contract owner can sign this action' : '';
  }
  $('#refresh').disabled = state.refreshing || state.busy;
  $('#last-sync').textContent = snap ? `${state.trusted ? 'Block' : 'Stale block'} ${snap.block.toLocaleString()}` : 'Not synced';
}
function renderQueue() {
  const query = $('#invoice-search').value.toLowerCase().trim();
  const filter = $('#invoice-filter').value;
  const rows = state.records.invoices.filter(record => {
    const invoice = state.snapshot?.invoices[record.id];
    const status = state.trusted ? invoiceStatus(invoice, state.snapshot?.suppliers[invoice?.supplierId], chainNow()) : 'Unverified';
    return `${record.label} ${record.id}`.toLowerCase().includes(query) && (filter === 'all' || status === filter);
  });
  $('#invoice-rows').innerHTML = rows.map(record => {
    const invoice = state.snapshot?.invoices[record.id];
    const status = state.trusted ? invoiceStatus(invoice, state.snapshot?.suppliers[invoice?.supplierId], chainNow()) : 'Unverified';
    return `<tr class="${state.selected === record.id ? 'selected' : ''}"><td><span class="invoice-label">${esc(record.label.startsWith('0x') ? short(record.id) : record.label)}</span><span class="sub-label">${invoice?.amount > 0n ? esc(recordLabel('suppliers', invoice.supplierId)) : esc(short(record.id))}</span></td><td class="numeric">${formatAmount(invoice?.amount)}</td><td>${badge(status)}</td><td><button class="inspect-button" data-inspect="${esc(record.id)}" aria-label="Inspect ${esc(record.label)}" aria-pressed="${state.selected === record.id}">→</button></td></tr>`;
  }).join('');
  $('#queue-empty').hidden = rows.length > 0;
  const filtered = state.records.invoices.length > 0;
  $('#queue-empty').classList.toggle('filtered', filtered);
  $('#queue-empty h3').textContent = filtered ? 'No matching invoices.' : 'No invoice is a safe default.';
  $('#queue-empty p').textContent = filtered ? 'Try another reference or choose all statuses.' : 'Track an existing invoice ID to read it from the contract, or approve a new one in owner controls.';
}
function renderInspector() {
  const id = state.selected;
  if (!id) {
    $('#inspector-body').innerHTML = initialInspector;
    $('#inspector-badge').textContent = 'NO INVOICE SELECTED';
    $('#inspector-badge').className = 'badge badge-neutral';
    $('#pay-invoice').disabled = true;
    $('#pay-hint').textContent = 'A connected operator and verified state are required.';
    return;
  }
  const invoice = state.snapshot?.invoices[id];
  const supplier = state.snapshot?.suppliers[invoice?.supplierId];
  const status = state.trusted ? invoiceStatus(invoice, supplier, chainNow()) : 'Unverified';
  $('#inspector-badge').textContent = status.toUpperCase();
  $('#inspector-badge').className = `badge badge-${statusTone(status)}`;
  const gates = paymentGates({ invoice, supplier, session: sessionForAccount(), balance: state.snapshot?.balance, now: chainNow() });
  $('#inspector-body').innerHTML = `<div class="inspector-content"><h3>${esc(recordLabel('invoices', id))}</h3><span class="sub-label mono" title="${esc(id)}">${esc(short(id))}</span><div class="amount-display">${formatAmount(invoice?.amount)} <small>tUSD8</small></div><div class="snapshot-compare"><div class="snapshot-row"><span>Approved beneficiary</span><strong>${addressValue(invoice?.beneficiary)}</strong><small>Invoice epoch ${invoice?.epoch ?? '—'}</small></div><div class="snapshot-row"><span>Current supplier</span><strong>${addressValue(supplier?.beneficiary)}</strong><small>Supplier epoch ${supplier?.epoch ?? '—'}</small></div></div><p class="field-note">Expires ${date(invoice?.expiresAt)}</p>${supplier?.pendingBeneficiary && supplier.pendingBeneficiary !== ZERO_ADDRESS ? `<p class="field-note">A beneficiary change is pending. Activation ${date(supplier.activateAfter)}; the current invoice will not follow the replacement.</p>` : ''}<ul class="gate-list">${gates.map(gate => `<li><span class="gate-icon ${state.trusted && gate.ok ? 'pass' : 'fail'}" aria-hidden="true">${state.trusted && gate.ok ? '✓' : '−'}</span><span>${esc(gate.label)}<span class="sr-only">: ${state.trusted && gate.ok ? 'passed' : 'not satisfied'}</span></span></li>`).join('')}</ul><div class="document-hash">DOCUMENT COMMITMENT · NOT THE DOCUMENT<code>${esc(invoice?.documentHash ?? 'No verified document hash')}</code></div></div>`;
  const allowed = canWrite() && gates.every(gate => gate.ok);
  $('#pay-invoice').disabled = !allowed;
  $('#pay-hint').textContent = allowed ? 'Checks pass at the last snapshot. Re-simulated before signing.' : !state.account ? 'Connect an operator wallet to evaluate its session.' : !fresh() ? 'Refresh verified state to unlock payment.' : 'Payment blocked: every safety check must pass for this wallet.';
}
function renderSuppliers() {
  const ids = [...new Set([...state.records.suppliers.map(r => r.id), ...Object.keys(state.snapshot?.suppliers ?? {})])];
  $('#supplier-list').innerHTML = ids.length ? ids.map(id => {
    const supplier = state.snapshot?.suppliers[id];
    return `<article class="supplier-record"><div><h3>${esc(recordLabel('suppliers', id))}</h3><span class="sub-label mono" title="${esc(id)}">${esc(short(id))}</span>${badge(!state.trusted ? 'Unverified' : !supplier || supplier.epoch === 0n ? 'Not found' : 'Registered')}</div><dl><dt>Beneficiary</dt><dd>${addressValue(supplier?.beneficiary)}</dd><dt>Current epoch</dt><dd>${supplier?.epoch ?? '—'}</dd></dl>${supplier && supplier.pendingBeneficiary !== ZERO_ADDRESS ? `<div class="pending-note"><strong>Change pending</strong><br>${esc(supplier.pendingBeneficiary)}<br>Activates no earlier than ${date(supplier.activateAfter)}. ${BigInt(chainNow()) >= supplier.activateAfter && state.trusted ? 'Ready for permissionless activation.' : 'The cooling-off period must finish first.'}</div>` : ''}</article>`;
  }).join('') : '<div class="simple-empty"><h3>No suppliers tracked yet.</h3><p>Track a supplier ID or register one in owner controls. There is no fabricated registry.</p></div>';
}
function renderSession() {
  const inspection = state.inspection?.operator.toLowerCase() === state.inspectOperator?.toLowerCase() ? state.inspection : null;
  const session = inspection?.session ?? state.snapshot?.session;
  const operator = inspection?.operator ?? state.snapshot?.operator;
  const valid = state.trusted && session?.active && session.expiresAt > BigInt(chainNow());
  $('#session-state').textContent = !state.trusted ? 'UNVERIFIED' : valid ? 'ACTIVE' : 'INACTIVE / EXPIRED';
  $('#session-state').className = `badge badge-${valid ? 'success' : 'neutral'}`;
  if (!session) { $('#session-detail').innerHTML = '<p class="muted">Connect a wallet or enter an operator address to read its session.</p>'; return; }
  const ratio = session.cap > 0n ? Number(session.spent * 10000n / session.cap) / 100 : 0;
  $('#session-detail').innerHTML = `<dl><div><dt>Operator address</dt><dd class="mono" style="font-size:11px">${esc(operator)}</dd></div><div><dt>Generation</dt><dd>${session.generation}</dd></div><div><dt>Total cap · tUSD8</dt><dd>${formatAmount(session.cap)}</dd></div><div><dt>Spent · tUSD8</dt><dd>${formatAmount(session.spent)}</dd></div><div><dt>Remaining cap · tUSD8</dt><dd>${formatAmount(session.cap > session.spent ? session.cap - session.spent : 0n)}</dd></div><div><dt>Expires · your local time</dt><dd style="font-size:11px">${date(session.expiresAt)}</dd></div></dl><div class="session-progress" role="meter" aria-label="Session cap spent" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${Math.min(100, ratio)}"><span style="width:${Math.min(100, ratio)}%"></span></div><p class="field-note" style="margin-top:12px">${state.trusted ? `Verified at block ${state.snapshot.block}.` : 'Last-known state is stale.'} Unspent cap is not reserved treasury funding.</p>`;
}
function renderActivity() {
  if (!state.transactions.length) return;
  $('#activity-list').innerHTML = [...state.transactions].reverse().map(tx => `<article class="activity-record"><strong>${esc(tx.title)}</strong>${badge(tx.status === 'confirmed' ? 'Confirmed' : tx.status === 'pending' ? 'Pending' : tx.status === 'failed' ? 'Failed' : 'Awaiting wallet')}<code>${esc(tx.hash ?? 'No transaction hash yet')}</code>${tx.receipt && tx.receipt.status === 1 && /^0x[0-9a-fA-F]{64}$/.test(tx.receipt.hash) ? `<a href="${EXPLORER}/tx/${tx.receipt.hash}" target="_blank" rel="noopener noreferrer">View confirmed receipt ↗</a>` : ''}<p class="activity-message">${esc(tx.message ?? '')}</p></article>`).join('');
}
function render() { renderHeader(); renderQueue(); renderInspector(); renderSuppliers(); renderSession(); renderActivity(); }

async function deployment() {
  const response = await fetch(new URL('./deployment.json', import.meta.url), { cache: 'no-store' });
  if (response.status === 404) return null;
  if (!response.ok) throw new Error(`Deployment config request failed (HTTP ${response.status}).`);
  return normalizeDeployment(await response.json());
}
async function refresh({ reloadConfig = false, quiet = false } = {}) {
  if (state.refreshing) return false;
  state.refreshing = true; state.trusted = false;
  const id = ++state.refreshId;
  render();
  try {
    if (reloadConfig) {
      const config = await deployment();
      const changed = config?.address.toLowerCase() !== state.config?.address.toLowerCase();
      state.config = config;
      state.abi = [...PAYEELATCH_ABI, ...(Array.isArray(config?.abi) ? config.abi.filter(fragment => typeof fragment === 'object' ? fragment.type === 'error' : String(fragment).startsWith('error ')) : [])];
      readContract = config ? new ethers.Contract(config.address, state.abi, rpc) : null;
      if (changed || !state.recordsLoaded) {
        state.snapshot = null; state.selected = null; state.inspection = null; state.inspectOperator = null;
        $('#pay-invoice').disabled = true;
        loadRecords(); state.recordsLoaded = true;
      }
    }
    if (!state.config) {
      state.snapshot = null;
      $('#rpc-status').textContent = 'No deployed contract configured';
      return false;
    }
    const operator = state.account ?? state.inspectOperator ?? state.config.operator ?? state.config.operatorAddress;
    const verifiedOperator = operator ? validAddress(operator) : null;
    const snapshot = await readSnapshot({ provider: rpc, contract: readContract, token, address: state.config.address, records: state.records, operator: verifiedOperator });
    if (id !== state.refreshId) return false;
    state.snapshot = snapshot; state.trusted = true;
    if (state.inspectOperator && state.account && state.inspectOperator.toLowerCase() !== state.account.toLowerCase()) await inspectSession(state.inspectOperator, snapshot.block);
    if (!quiet) notice('');
    return true;
  } catch (error) {
    state.trusted = false;
    $('#rpc-status').textContent = 'Read failed · writes locked';
    notice(`State could not be verified: ${explainError(error, readContract?.interface)}`);
    return false;
  } finally { state.refreshing = false; render(); }
}
function validAddress(value) {
  if (!ethers.isAddress(value) || value.toLowerCase() === ZERO_ADDRESS) throw new Error('Enter a valid nonzero wallet address.');
  return ethers.getAddress(value);
}
async function switchChain() {
  const injected = window.ethereum;
  if (!injected) throw new Error('No injected wallet detected. Open this page in a wallet-enabled browser or install an EIP-1193 wallet. Never share a private key.');
  try { await injected.request({ method: 'wallet_switchEthereumChain', params: [{ chainId: '0xabe5' }] }); }
  catch (error) {
    if (Number(error.code) !== 4902 && Number(error?.data?.originalError?.code) !== 4902) throw error;
    await injected.request({ method: 'wallet_addEthereumChain', params: [{ chainId: '0xabe5', chainName: 'QDay Aevum Testnet', nativeCurrency: { name: 'Test QDAY', symbol: 'tQDAY', decimals: 18 }, rpcUrls: [RPC_URL], blockExplorerUrls: [EXPLORER] }] });
    await injected.request({ method: 'wallet_switchEthereumChain', params: [{ chainId: '0xabe5' }] });
  }
  state.chain = Number(BigInt(await injected.request({ method: 'eth_chainId' })));
  if (state.chain !== CHAIN_ID) throw new Error('Wallet is still not on Aevum chain 44005.');
  browserProvider = new ethers.BrowserProvider(injected, 'any');
}
async function connect() {
  try {
    if (!window.ethereum) throw new Error('No wallet detected. Use an injected EIP-1193 wallet in your browser. Read-only contract inspection does not require a wallet.');
    const accounts = await window.ethereum.request({ method: 'eth_requestAccounts' });
    if (!accounts.length) throw new Error('Your wallet did not provide an account.');
    state.account = validAddress(accounts[0]);
    await switchChain();
    $('#inspect-operator').value = state.account;
    notice('Wallet connected on Aevum. Connection does not authorize any token spend.', true);
    await refresh({ quiet: true });
  } catch (error) { notice(explainError(error)); }
  finally { render(); }
}
async function inspectSession(operator, blockNumber) {
  const result = await readContract.sessions(operator, { blockTag: blockNumber ?? state.snapshot.block });
  // Separate inspection never grants or replaces the connected wallet's session.
  const session = { cap: result[0], spent: result[1], expiresAt: result[2], generation: result[3], active: result[4] };
  state.inspection = { session, operator, block: blockNumber ?? state.snapshot.block };
  renderSession();
}

function openWatch(kind) {
  state.watchKind = kind;
  $('#watch-title').textContent = kind === 'suppliers' ? 'Track a supplier' : 'Track an invoice';
  $('#watch-form').reset(); $('#watch-error').hidden = true;
  $('#watch-dialog').showModal();
}
function buildReview(form) {
  const method = form.dataset.action;
  const values = Object.fromEntries(new FormData(form));
  const records = [];
  const rows = [];
  const getId = (kind, value) => {
    const record = resolveId(value, ethers.id); records.push({ kind, record });
    rows.push([kind === 'suppliers' ? 'Supplier ID' : 'Invoice ID', `${record.label}\n${record.id}`]);
    return record.id;
  };
  let args;
  const expiry = () => { const result = parseExpiry(values.expiry, chainNow()); rows.push(['Expiry', date(result)]); return result; };
  const amount = () => { const result = parseAmount(values.amount); rows.push([method === 'setSession' ? 'Session cap' : 'Amount', `${formatAmount(result)} tUSD8`]); return result; };
  const address = name => { const result = validAddress(values[name]); rows.push([name === 'beneficiary' ? 'Beneficiary' : name === 'operator' ? 'Operator' : 'Destination', result]); return result; };
  if (method === 'registerSupplier' || method === 'scheduleBeneficiary') args = [getId('suppliers', values.supplier), address('beneficiary')];
  else if (method === 'cancelBeneficiary' || method === 'activateBeneficiary') args = [getId('suppliers', values.supplier)];
  else if (method === 'approveInvoice') {
    const invoice = getId('invoices', values.invoice), supplier = getId('suppliers', values.supplier), units = amount(), until = expiry();
    const hash = values.documentHash.trim();
    if (!/^0x[0-9a-fA-F]{64}$/.test(hash) || hash.toLowerCase() === ZERO_HASH) throw new Error('Document hash must be a nonzero bytes32 hex value. Never paste document contents or PII.');
    rows.push(['Document hash', hash]); args = [invoice, supplier, units, until, hash];
  } else if (method === 'cancelInvoice') args = [getId('invoices', values.invoice)];
  else if (method === 'setSession') args = [address('operator'), amount(), expiry()];
  else if (method === 'revokeSession') args = [address('operator')];
  else if (method === 'withdraw') args = [address('to'), amount()];
  else throw new Error('Unknown contract action.');
  return { method, args, rows, records, ownerOnly: method !== 'activateBeneficiary' };
}
function openReview(review) {
  if (!canWrite(review.ownerOnly)) throw new Error('Connect the correct wallet on Aevum and refresh verified state before signing. Owner actions require the contract owner.');
  state.pendingReview = { ...review, account: state.account, contract: state.config.address };
  $('#review-title').textContent = txNames[review.method];
  $('#review-description').textContent = review.method === 'activateBeneficiary' ? 'Activation invalidates old unpaid invoice snapshots for this supplier.' : review.method === 'setSession' ? 'This explicit grant resets spent and advances the session generation.' : review.method === 'payInvoice' ? 'Only the beneficiary and amount already approved onchain can receive this payment.' : 'Review the exact contract action. The owner controls permissions; the dashboard does not hold keys.';
  $('#review-values').innerHTML = [['Contract', state.config.address], ['Signing wallet', state.account], ...review.rows].map(([label, value]) => `<dt>${esc(label)}</dt><dd>${esc(value).replace(/\n/g, '<br>')}</dd>`).join('');
  $('#review-dialog').showModal();
}
async function confirmTransaction() {
  const review = state.pendingReview;
  if (!review || state.busy) return;
  $('#review-dialog').close();
  try {
    if (review.account !== state.account || review.contract !== state.config?.address) throw new Error('Account or deployment changed. Review this action again.');
    if (!await refresh({ quiet: true })) throw new Error('Cannot submit while live state is unverified.');
    if (!canWrite(review.ownerOnly)) throw new Error('Wallet permissions changed. Reconnect the authorized account.');
    await switchChain();
    const signer = await browserProvider.getSigner();
    if ((await signer.getAddress()).toLowerCase() !== review.account.toLowerCase()) throw new Error('Signing account changed. Review again.');
    if (review.method === 'payInvoice') {
      const invoice = state.snapshot.invoices[review.args[0]];
      const gates = paymentGates({ invoice, supplier: state.snapshot.suppliers[invoice?.supplierId], session: sessionForAccount(), balance: state.snapshot.balance, now: chainNow() });
      if (!gates.every(gate => gate.ok)) throw new Error('Payment blocked by refreshed safety checks. Inspect the selected invoice again.');
    }
    state.busy = true; document.body.classList.add('busy'); render();
    const entry = { title: txNames[review.method], status: 'simulating', message: 'Simulating with the connected signing account. Nothing submitted yet.' };
    state.transactions.push(entry);
    try {
      const contract = new ethers.Contract(state.config.address, state.abi, signer);
      const receipt = await submitTransaction({ contract, method: review.method, args: review.args, onState: event => {
        Object.assign(entry, event);
        entry.message = event.status === 'simulating' ? 'Running eth_call before opening the wallet.' : event.status === 'signing' ? 'Confirm the transaction in your wallet. Nothing submitted yet.' : event.status === 'pending' ? 'Submitted. Waiting for a mined receipt; this is not a confirmed payment.' : `Confirmed onchain in block ${event.blockNumber}.`;
        notice(`${entry.title}: ${entry.message}`, true); renderActivity();
      } });
      entry.receipt = { hash: receipt.hash, status: Number(receipt.status), blockNumber: receipt.blockNumber };
      for (const { kind, record } of review.records ?? []) remember(kind, record);
      if (review.method === 'approveInvoice') state.selected = review.args[0];
      notice(`${entry.title} confirmed at block ${receipt.blockNumber}. View the actual receipt in Transaction log.`, true);
      await refresh({ quiet: true });
    } catch (error) {
      entry.status = 'failed'; entry.message = explainError(error, readContract?.interface);
      notice(`${entry.title} failed: ${entry.message}`); renderActivity();
    }
  } catch (error) { notice(explainError(error, readContract?.interface)); }
  finally { state.pendingReview = null; state.busy = false; document.body.classList.remove('busy'); render(); }
}

$$('[data-view]').forEach(button => button.addEventListener('click', () => {
  $$('.view').forEach(view => { view.hidden = view.id !== `view-${button.dataset.view}`; });
  $$('[data-view]').forEach(item => { item.classList.toggle('active', item === button); if (item === button) item.setAttribute('aria-current', 'page'); else item.removeAttribute('aria-current'); });
  $('#breadcrumb-current').textContent = ({ invoices: 'Invoice queue', suppliers: 'Supplier registry', sessions: 'Operator sessions', activity: 'Transaction log' })[button.dataset.view];
}));
$$('[data-open-watch]').forEach(button => button.addEventListener('click', () => openWatch(button.dataset.openWatch)));
$$('[data-close-dialog]').forEach(button => button.addEventListener('click', () => button.closest('dialog').close()));
$('#watch-form').addEventListener('submit', async event => {
  event.preventDefault();
  try {
    const record = resolveId(new FormData(event.currentTarget).get('record'), ethers.id);
    remember(state.watchKind, record);
    if (state.watchKind === 'invoices') state.selected = record.id;
    $('#watch-dialog').close(); render();
    if (state.config) await refresh();
    else notice('ID saved locally. No deployment is configured; no onchain approval or payment has occurred.', true);
  } catch (error) { $('#watch-error').textContent = explainError(error); $('#watch-error').hidden = false; }
});
$('#invoice-search').addEventListener('input', renderQueue);
$('#invoice-filter').addEventListener('change', renderQueue);
$('#invoice-rows').addEventListener('click', event => {
  const button = event.target.closest('[data-inspect]');
  if (!button) return;
  state.selected = button.dataset.inspect; renderQueue(); renderInspector();
});
$$('form[data-action]').forEach(form => form.addEventListener('submit', event => { event.preventDefault(); try { openReview(buildReview(form)); } catch (error) { notice(explainError(error)); } }));
$('#pay-invoice').addEventListener('click', () => {
  try {
    const invoice = state.snapshot?.invoices[state.selected];
    if (!invoice) throw new Error('Select a verified invoice first.');
    openReview({ method: 'payInvoice', args: [state.selected], ownerOnly: false, records: [], rows: [['Invoice', `${recordLabel('invoices', state.selected)}\n${state.selected}`], ['Beneficiary', invoice.beneficiary], ['Epoch', invoice.epoch], ['Amount', `${formatAmount(invoice.amount)} tUSD8`]] });
  } catch (error) { notice(explainError(error)); }
});
$('#confirm-transaction').addEventListener('click', confirmTransaction);
$('#connect-wallet').addEventListener('click', connect);
$('#refresh').addEventListener('click', () => refresh({ reloadConfig: true }));
$('#inspect-session').addEventListener('submit', async event => {
  event.preventDefault();
  try {
    state.inspectOperator = validAddress($('#inspect-operator').value.trim());
    if (!state.config || !state.snapshot || !fresh()) throw new Error('A verified deployment and fresh state are required to inspect sessions.');
    await inspectSession(state.inspectOperator);
    notice(`Read session for ${short(state.inspectOperator)} at block ${state.snapshot.block}. This does not change your connected signing account.`, true);
  } catch (error) { notice(explainError(error, readContract?.interface)); }
});
$('#document-file').addEventListener('change', async event => {
  const file = event.target.files[0];
  if (!file) return;
  try {
    if (file.size > 25 * 1024 * 1024) throw new Error('Choose a document smaller than 25 MB for local hashing.');
    const hash = ethers.keccak256(new Uint8Array(await file.arrayBuffer()));
    $('[name="documentHash"]').value = hash;
    notice('Document hashed locally with keccak256. The file was not uploaded; only the hash will be included if you approve.', true);
  } catch (error) { notice(explainError(error)); }
});
$('#copy-address').addEventListener('click', async () => { try { await navigator.clipboard.writeText(state.config.address); notice('Verified contract address copied. Fund only with the specified tUSD8 token.', true); } catch { notice('Clipboard unavailable. Copy the verified contract address from Treasury controls.'); } });
if (window.ethereum?.on) {
  window.ethereum.on('accountsChanged', async accounts => { state.account = accounts[0] ? validAddress(accounts[0]) : null; state.pendingReview = null; $('#review-dialog').close(); state.trusted = false; render(); await refresh({ quiet: true }); });
  window.ethereum.on('chainChanged', chain => { state.chain = Number(BigInt(chain)); state.pendingReview = null; $('#review-dialog').close(); render(); });
  window.ethereum.on('disconnect', () => { state.account = null; browserProvider = null; render(); });
}
window.addEventListener('storage', event => { if (event.key === storageKey()) { state.records = readRecords(event.newValue); render(); if (state.config) refresh({ quiet: true }); } });
window.addEventListener('unhandledrejection', event => { notice(`Unexpected request failure: ${explainError(event.reason, readContract?.interface)}`); });
setInterval(() => {
  if (state.trusted && !fresh()) { state.trusted = false; notice('Snapshot is over 60 seconds old. Refresh state before authorizing any transaction.', true); }
  renderHeader(); renderInspector();
}, 10000);
render();
await refresh({ reloadConfig: true, quiet: true });
