export const CHAIN_ID = 44005;
export const RPC_URL = 'https://rpc-test.qday.info';
export const EXPLORER = 'https://explorer-test.qday.info';
export const TOKEN = '0x456569838f1d43009A91ebA4263147Afd7233483';
export const ZERO_ADDRESS = '0x0000000000000000000000000000000000000000';
export const ZERO_HASH = `0x${'0'.repeat(64)}`;

export function invoiceStatus(invoice, supplier, now) {
  if (!invoice || BigInt(invoice.amount) === 0n) return 'Not found';
  if (invoice.paid) return 'Paid';
  if (invoice.cancelled) return 'Cancelled';
  if (BigInt(invoice.expiresAt) <= BigInt(now)) return 'Expired';
  if (!supplier) return 'Unverified';
  if (BigInt(invoice.epoch) !== BigInt(supplier.epoch) || invoice.beneficiary.toLowerCase() !== supplier.beneficiary.toLowerCase()) return 'Beneficiary changed';
  return 'Ready';
}

export function paymentGates({ invoice, supplier, session, balance, now }) {
  const exists = !!invoice && BigInt(invoice.amount) > 0n;
  return [
    { id: 'invoice', label: 'Approved & unpaid', ok: exists && !invoice.paid && !invoice.cancelled },
    { id: 'beneficiary', label: 'Beneficiary snapshot matches', ok: exists && !!supplier && BigInt(invoice.epoch) === BigInt(supplier.epoch) && invoice.beneficiary.toLowerCase() === supplier.beneficiary.toLowerCase() },
    { id: 'expiry', label: 'Invoice within expiry', ok: exists && BigInt(invoice.expiresAt) > BigInt(now) },
    { id: 'session', label: 'Operator session active', ok: !!session && session.active && BigInt(session.expiresAt) > BigInt(now) },
    { id: 'cap', label: 'Session cap sufficient', ok: exists && !!session && BigInt(session.cap) - BigInt(session.spent) >= BigInt(invoice.amount) },
    { id: 'balance', label: 'Wallet funds sufficient', ok: exists && balance != null && BigInt(balance) >= BigInt(invoice.amount) },
  ];
}

export function normalizeDeployment(config) {
  if (config === null) return null;
  if (!config || typeof config !== 'object') throw new Error('Deployment config must contain a contract address.');
  const chainId = config.chainId ?? config.chain_id;
  if (chainId != null && Number(chainId) !== CHAIN_ID) throw new Error('Deployment must use Aevum chain 44005.');
  const candidate = config.address ?? config.latch ?? config.payeeLatch ?? config.payeeLatchAddress ?? config.contractAddress ?? config.contracts?.PayeeLatch;
  const address = typeof candidate === 'object' ? candidate?.address : candidate;
  if (!/^0x[0-9a-fA-F]{40}$/.test(address ?? '') || address.toLowerCase() === ZERO_ADDRESS) throw new Error('Deployment contract address is missing or invalid.');
  const token = typeof config.token === 'object' ? config.token?.address : config.token;
  if (token && token.toLowerCase() !== TOKEN.toLowerCase()) throw new Error('Deployment must use the verified six-decimal tUSD8 token.');
  return { ...config, address, chainId: CHAIN_ID };
}

export function parseExpiry(value, now) {
  const seconds = Math.floor(Date.parse(value) / 1000);
  if (!Number.isSafeInteger(seconds)) throw new Error('Enter a valid expiry date.');
  if (seconds <= Number(now)) throw new Error('Expiry must be in the future.');
  return BigInt(seconds);
}

export function explainError(error, contractInterface) {
  if (error?.code === 4001 || error?.code === 'ACTION_REJECTED') return 'Wallet request rejected. Nothing was submitted.';
  const data = error?.data?.data ?? error?.data ?? error?.info?.error?.data?.data ?? error?.info?.error?.data ?? error?.error?.data;
  if (typeof data === 'string' && contractInterface) {
    try { const decoded = contractInterface.parseError(data); if (decoded) return `${decoded.name}(${Array.from(decoded.args).map(String).join(', ')})`; } catch {}
  }
  const message = error?.reason ?? error?.revert?.name ?? error?.info?.error?.message ?? error?.error?.message ?? error?.shortMessage ?? error?.message ?? 'Request failed. Please retry.';
  return `${message}${typeof data === 'string' && data !== '0x' ? ` · Revert data: ${data}` : ''}`;
}

export function resolveId(value, hashUtf8) {
  const label = String(value).trim();
  if (!label || label.length > 200) throw new Error('Enter a label of 1–200 characters or an existing bytes32 ID.');
  let id;
  if (label.startsWith('0x')) {
    if (!/^0x[0-9a-fA-F]{64}$/.test(label)) throw new Error('Explicit IDs must be a full bytes32 hex value.');
    id = label;
  } else id = hashUtf8(label);
  if (id.toLowerCase() === ZERO_HASH) throw new Error('ID cannot be zero.');
  return { id, label };
}

export function readRecords(json) {
  let raw;
  try { raw = JSON.parse(json); } catch { raw = {}; }
  const clean = key => {
    const seen = new Set();
    return (Array.isArray(raw?.[key]) ? raw[key] : []).filter(item => {
      if (!/^0x[0-9a-fA-F]{64}$/.test(item?.id ?? '') || item.id.toLowerCase() === ZERO_HASH || typeof item.label !== 'string' || seen.has(item.id.toLowerCase())) return false;
      seen.add(item.id.toLowerCase()); return true;
    }).map(({ id, label }) => ({ id, label: label.slice(0, 200) }));
  };
  return { suppliers: clean('suppliers'), invoices: clean('invoices') };
}

export function parseAmount(value) {
  const text = String(value).trim();
  if (!/^\d+(?:\.\d{1,6})?$/.test(text)) throw new Error('Enter a positive amount with at most 6 decimal places.');
  const [whole, fraction = ''] = text.split('.');
  const units = BigInt(whole) * 1000000n + BigInt(fraction.padEnd(6, '0'));
  if (units <= 0n || units >= 2n ** 256n) throw new Error('Amount must be positive and fit uint256.');
  return units;
}

export function formatAmount(value) {
  if (value === null || value === undefined) return '—';
  const units = BigInt(value);
  const whole = (units / 1000000n).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
  const fraction = (units % 1000000n).toString().padStart(6, '0').replace(/0+$/, '');
  return `${whole}${fraction ? `.${fraction}` : ''}`;
}
