import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { readFile, mkdir } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { chromium } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';
import { Interface, id } from '../vendor/ethers-6.13.5.min.js';
import { PAYEELATCH_ABI, TOKEN_ABI } from '../abi.js';

const root = path.resolve(fileURLToPath(new URL('..', import.meta.url)));
const address = '0x1111111111111111111111111111111111111111';
const owner = '0x2222222222222222222222222222222222222222';
const beneficiary = '0x3333333333333333333333333333333333333333';
const token = '0x456569838f1d43009A91ebA4263147Afd7233483';
const zero = '0x0000000000000000000000000000000000000000';
const contract = new Interface(PAYEELATCH_ABI), erc20 = new Interface(TOKEN_ABI);
const server = http.createServer(async (req, res) => {
  try {
    const relative = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
    const file = path.resolve(root, `.${relative === '/' ? '/index.html' : relative}`);
    if (!file.startsWith(root + path.sep)) { res.writeHead(403).end(); return; }
    const body = await readFile(file);
    const type = { '.js': 'text/javascript', '.html': 'text/html', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml' }[path.extname(file)] ?? 'application/octet-stream';
    res.writeHead(200, { 'Content-Type': type }); res.end(body);
  } catch { res.writeHead(404).end('Not found'); }
});
let browser, base;
test.before(async () => {
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
  browser = await chromium.launch({ headless: true });
  await mkdir(path.join(root, 'evidence'), { recursive: true });
});
test.after(async () => { await browser?.close(); await new Promise(resolve => server.close(resolve)); });

async function noDeployment(page) { await page.route('**/deployment.json', route => route.fulfill({ status: 404, body: 'Not found' })); }
async function fixtureRPC(page, { stale = false } = {}) {
  await page.route('**/deployment.json', route => route.fulfill({ json: { address, chainId: 44005, invoices: ['INV-TEST'], suppliers: ['Northstar'] } }));
  await page.route('https://rpc-test.qday.info/**', async route => {
    const req = route.request().postDataJSON();
    const handle = ({ id: reqId, method, params }) => {
      let result;
      if (method === 'eth_chainId') result = '0xabe5';
      else if (method === 'eth_getCode') result = '0x6000';
      else if (method === 'eth_blockNumber') result = '0x64';
      else if (method === 'eth_getBlockByNumber') result = { number: '0x64', hash: '0x' + 'aa'.repeat(32), parentHash: '0x' + 'bb'.repeat(32), timestamp: '0x77359400', nonce: '0x0000000000000000', difficulty: '0x0', gasLimit: '0x1c9c380', gasUsed: '0x0', miner: zero, extraData: '0x', transactions: [], baseFeePerGas: '0x1' };
      else if (method === 'eth_call') {
        const isToken = params[0].to.toLowerCase() === token.toLowerCase();
        const iface = isToken ? erc20 : contract;
        const parsed = iface.parseTransaction({ data: params[0].data });
        const values = { owner: [owner], token: [token], rotationDelay: [3600n], balanceOf: [100000000n], decimals: [6n], invoices: [id('Northstar'), beneficiary, 1n, 12500000n, 2200000000n, id('document'), false, false], suppliers: [beneficiary, stale ? 2n : 1n, zero, 0n], sessions: [50000000n, 0n, 2200000000n, 1n, true] };
        result = iface.encodeFunctionResult(parsed.name, values[parsed.name]);
      } else return { jsonrpc: '2.0', id: reqId, error: { code: -32601, message: `Unsupported test RPC ${method}` } };
      return { jsonrpc: '2.0', id: reqId, result };
    };
    await route.fulfill({ json: Array.isArray(req) ? req.map(handle) : handle(req) });
  });
}

test('browser: undeployed desktop/mobile are honest, responsive, accessible and persist IDs', async () => {
  const context = await browser.newContext({ viewport: { width: 1440, height: 1080 } });
  const page = await context.newPage();
  const errors = []; page.on('pageerror', error => errors.push(error.message));
  await noDeployment(page); await page.goto(base);
  await page.waitForFunction(() => document.querySelector('#deployment-title').textContent === 'No deployment configured' && !document.querySelector('#refresh').disabled);
  assert.equal(await page.locator('#treasury').innerText(), '—');
  const accessibility = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21aa']).analyze();
  assert.deepEqual(accessibility.violations.map(v => ({ id: v.id, nodes: v.nodes.map(n => ({ target: n.target, summary: n.failureSummary })) })), []);
  assert.equal(await page.locator('#pay-invoice').isDisabled(), true);
  await page.screenshot({ path: path.join(root, 'evidence/desktop-undeployed.png'), fullPage: true });
  await page.getByRole('button', { name: 'Connect wallet' }).click();
  await page.getByRole('status').filter({ hasText: 'No wallet detected' }).waitFor();
  await page.getByRole('button', { name: 'Track your first invoice' }).click();
  await page.locator('#watch-form input').fill('0xbad');
  await page.getByRole('button', { name: 'Track record', exact: true }).click();
  assert.match(await page.locator('#watch-error').innerText(), /bytes32/);
  await page.locator('#watch-form input').fill('<img src=x onerror=alert(1)>');
  await page.getByRole('button', { name: 'Track record', exact: true }).click();
  assert.equal(await page.locator('#invoice-rows img').count(), 0);
  assert.match(await page.locator('#invoice-rows').innerText(), /<img src=x/);
  await page.reload(); await page.locator('#invoice-rows tr').waitFor();
  assert.equal(await page.locator('#invoice-rows tr').count(), 1);
  await page.setViewportSize({ width: 390, height: 844 });
  assert.equal(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth), true);
  for (const width of [320, 375, 768]) {
    await page.setViewportSize({ width, height: 900 });
    assert.equal(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth), true, `overflow at ${width}px: ${JSON.stringify(await page.evaluate(() => [...document.querySelectorAll('body *')].filter(el => el.getBoundingClientRect().right > innerWidth + 1).map(el => ({ tag: el.tagName, id: el.id, cls: el.className, right: el.getBoundingClientRect().right })).slice(0, 15)))}`);
  }
  await page.setViewportSize({ width: 390, height: 844 });
  const mobileA11y = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21aa']).analyze();
  assert.deepEqual(mobileA11y.violations.map(v => v.id), []);
  await page.evaluate(() => localStorage.clear());
  await page.reload();
  await page.waitForFunction(() => !document.querySelector('#refresh').disabled);
  await page.screenshot({ path: path.join(root, 'evidence/mobile-undeployed.png'), fullPage: true });
  await page.locator('[data-view="suppliers"]').click();
  assert.equal(await page.locator('#view-suppliers').isVisible(), true);
  await page.locator('[data-view="sessions"]').click();
  assert.equal(await page.locator('#view-sessions').isVisible(), true);
  assert.deepEqual(errors, []);
  await page.close();
});

test('browser: verified RPC fixture renders real decoded fields and blocks stale beneficiary', async () => {
  const page = await browser.newPage({ viewport: { width: 1440, height: 1080 } });
  const errors = []; page.on('pageerror', error => errors.push(error.message));
  await fixtureRPC(page, { stale: true }); await page.goto(base);
  await page.waitForFunction(() => document.querySelector('#deployment-badge').textContent === 'TESTNET LIVE');
  assert.equal(await page.locator('#treasury').innerText(), '100');
  await page.getByRole('button', { name: 'Inspect INV-TEST' }).click();
  assert.equal(await page.locator('#inspector-badge').innerText(), 'BENEFICIARY CHANGED');
  assert.equal(await page.locator('#pay-invoice').isDisabled(), true);
  assert.match(await page.locator('#inspector-body').innerText(), /12.5/);
  assert.match(await page.locator('#inspector-body').innerText(), /Supplier epoch 2/);
  await page.screenshot({ path: path.join(root, 'evidence/desktop-safety-fixture-NOT-LIVE.png'), fullPage: true });
  assert.deepEqual(errors, []);
  await page.close();
});

test('browser: removing deployment clears selected invoice and stale inspector contents', async () => {
  const page = await browser.newPage();
  await fixtureRPC(page);
  await page.goto(base);
  await page.waitForFunction(() => document.querySelector('#deployment-badge').textContent === 'TESTNET LIVE');
  await page.getByRole('button', { name: 'Inspect INV-TEST' }).click();
  assert.match(await page.locator('#inspector-body').innerText(), /12.5/);
  await noDeployment(page);
  await page.getByRole('button', { name: 'Refresh state' }).click();
  await page.waitForFunction(() => !document.querySelector('#refresh').disabled);
  assert.equal(await page.locator('#inspector-badge').innerText(), 'NO INVOICE SELECTED');
  assert.doesNotMatch(await page.locator('#inspector-body').innerText(), /12.5/);
  assert.equal(await page.locator('#pay-invoice').isDisabled(), true);
  await page.close();
});

test('browser: inspected operator persists across refresh without replacing the signing session', async () => {
  const page = await browser.newPage();
  await fixtureRPC(page);
  await page.addInitScript(({ beneficiary }) => { window.ethereum = { on() {}, async request({ method }) { if (method === 'eth_requestAccounts' || method === 'eth_accounts') return [beneficiary]; if (method === 'eth_chainId') return '0xabe5'; if (method === 'wallet_switchEthereumChain') return null; throw Error(method); } }; }, { beneficiary });
  await page.goto(base);
  await page.waitForFunction(() => document.querySelector('#deployment-badge').textContent === 'TESTNET LIVE');
  await page.getByRole('button', { name: 'Connect wallet' }).click();
  await page.waitForFunction(() => document.querySelector('#owner-role').textContent === 'CONNECTED AS NON-OWNER');
  await page.locator('[data-view="sessions"]').click();
  await page.locator('#inspect-operator').fill(owner);
  await page.getByRole('button', { name: 'Inspect', exact: true }).click();
  await page.waitForFunction(() => document.querySelector('#session-detail').textContent.includes('0x2222222222222222222222222222222222222222'));
  await page.getByRole('button', { name: 'Refresh state' }).click();
  await page.waitForFunction(() => !document.querySelector('#refresh').disabled);
  assert.match(await page.locator('#session-detail').innerText(), new RegExp(owner));
  await page.close();
});

test('browser: every owner action opens a precise review and operator payment uses the selected snapshot', async () => {
  const page = await browser.newPage();
  await fixtureRPC(page);
  await page.addInitScript(({ owner }) => { window.ethereum = { on() {}, async request({ method }) { if (method === 'eth_requestAccounts' || method === 'eth_accounts') return [owner]; if (method === 'eth_chainId') return '0xabe5'; if (method === 'wallet_switchEthereumChain') return null; throw Error(method); } }; }, { owner });
  await page.goto(base);
  await page.waitForFunction(() => document.querySelector('#deployment-badge').textContent === 'TESTNET LIVE');
  await page.getByRole('button', { name: 'Connect wallet' }).click();
  await page.waitForFunction(() => document.querySelector('#owner-role').textContent === 'CONNECTED AS OWNER');
  await page.locator('.control-group').evaluateAll(groups => groups.forEach(group => { group.open = true; }));
  for (const method of ['registerSupplier','scheduleBeneficiary','activateBeneficiary','cancelBeneficiary','approveInvoice','cancelInvoice','setSession','revokeSession','withdraw']) {
    const form = page.locator(`form[data-action="${method}"]`);
    for (const name of ['supplier','invoice']) if (await form.locator(`[name="${name}"]`).count()) await form.locator(`[name="${name}"]`).fill(name === 'supplier' ? 'Northstar' : 'INV-NEW');
    for (const name of ['beneficiary','to','operator']) if (await form.locator(`[name="${name}"]`).count()) await form.locator(`[name="${name}"]`).fill(beneficiary);
    if (await form.locator('[name="amount"]').count()) await form.locator('[name="amount"]').fill('12.000001');
    if (await form.locator('[name="expiry"]').count()) await form.locator('[name="expiry"]').fill('2040-01-01T12:00');
    if (await form.locator('[name="documentHash"]').count()) await form.locator('[name="documentHash"]').fill(id('private-document'));
    await form.locator('[type="submit"]').click();
    assert.equal(await page.locator('#review-dialog').isVisible(), true, method);
    assert.match(await page.locator('#review-values').innerText(), new RegExp(address), method);
    if (['approveInvoice','setSession','withdraw'].includes(method)) assert.match(await page.locator('#review-values').innerText(), /12\.000001 tUSD8/, method);
    await page.locator('#review-dialog [data-close-dialog]').last().click();
  }
  await page.locator('[data-view="invoices"]').click();
  await page.getByRole('button', { name: 'Inspect INV-TEST' }).click();
  assert.equal(await page.locator('#pay-invoice').isEnabled(), true);
  await page.locator('#pay-invoice').click();
  assert.match(await page.locator('#review-values').innerText(), /12\.5 tUSD8/);
  assert.match(await page.locator('#review-values').innerText(), new RegExp(beneficiary));
  await page.close();
});

test('browser: injected wallet adds Aevum, owner reviews calldata and sees a simulation revert', async () => {
  const page = await browser.newPage({ viewport: { width: 1440, height: 1080 } });
  await fixtureRPC(page);
  await page.addInitScript(({ owner }) => {
    let chain = '0x1', added = false;
    window.walletCalls = [];
    window.ethereum = { on() {}, async request({ method, params }) {
      window.walletCalls.push({ method, params });
      if (method === 'eth_requestAccounts' || method === 'eth_accounts') return [owner];
      if (method === 'eth_chainId') return chain;
      if (method === 'wallet_switchEthereumChain') { if (!added) throw Object.assign(new Error('Unknown chain'), { code: 4902 }); chain = '0xabe5'; return null; }
      if (method === 'wallet_addEthereumChain') { added = true; return null; }
      if (method === 'eth_call') throw { code: 3, message: 'execution reverted: Unauthorized', data: '0x82b42900' };
      throw new Error(`Unexpected wallet call ${method}`);
    } };
  }, { owner });
  await page.goto(base);
  await page.waitForFunction(() => document.querySelector('#deployment-badge').textContent === 'TESTNET LIVE');
  await page.getByRole('button', { name: 'Connect wallet' }).click();
  await page.waitForFunction(() => document.querySelector('#owner-role').textContent === 'CONNECTED AS OWNER');
  const added = await page.evaluate(() => window.walletCalls.find(c => c.method === 'wallet_addEthereumChain'));
  assert.equal(added.params[0].chainId, '0xabe5');
  assert.equal(added.params[0].rpcUrls[0], 'https://rpc-test.qday.info');
  await page.locator('details').filter({ has: page.locator('form[data-action="registerSupplier"]') }).locator('summary').click();
  await page.locator('form[data-action="registerSupplier"] [name="supplier"]').fill('Supplier new');
  await page.locator('form[data-action="registerSupplier"] [name="beneficiary"]').fill(beneficiary);
  await page.getByRole('button', { name: 'Review registration' }).click();
  assert.equal(await page.locator('#review-dialog').isVisible(), true);
  assert.match(await page.locator('#review-values').innerText(), new RegExp(id('Supplier new')));
  assert.match(await page.locator('#review-values').innerText(), new RegExp(beneficiary));
  await page.getByRole('button', { name: 'Continue to wallet' }).click();
  await page.waitForFunction(() => document.querySelector('#notice').textContent.includes('Unauthorized'));
  assert.equal(await page.locator('#activity-list a').count(), 0);
  assert.equal(await page.evaluate(() => window.walletCalls.some(c => c.method === 'eth_sendTransaction')), false);
  assert.equal(await page.locator('#review-dialog').isVisible(), false);
  await page.close();
});
