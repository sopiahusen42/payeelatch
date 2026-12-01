import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { Interface, id, parseUnits } from '../vendor/ethers-6.13.5.min.js';
import { PAYEELATCH_ABI } from '../abi.js';
import { resolveId, parseAmount } from '../core.js';

test('vendored ethers produces UTF-8 keccak IDs and exact contract calldata', () => {
  assert.equal(resolveId('hello', id).id, '0x1c8aff950685c2ed4bc3174f3472287b56d9517b9c948127319a09a7a36deac8');
  assert.equal(parseAmount('12.345678'), parseUnits('12.345678', 6));
  const iface = new Interface(PAYEELATCH_ABI);
  const data = iface.encodeFunctionData('approveInvoice', [id('I-1'), id('S-1'), 12345678n, 1893456000n, id('document')]);
  const decoded = iface.decodeFunctionData('approveInvoice', data);
  assert.equal(decoded.amount, 12345678n);
  for (const name of ['registerSupplier','scheduleBeneficiary','cancelBeneficiary','activateBeneficiary','cancelInvoice','setSession','revokeSession','payInvoice','withdraw']) assert.ok(iface.getFunction(name), name);
});

test('dashboard exposes accessible safety-first views and every owner action', async () => {
  let html = ''; try { html = await readFile(new URL('../index.html', import.meta.url), 'utf8'); } catch {}
  assert.match(html, /Invoice control room/, 'working dashboard is not implemented');
  assert.match(html, /name="viewport"/);
  assert.match(html, /aria-live="polite"/);
  assert.match(html, /type="module" src="\.\/app.js"/);
  for (const name of ['registerSupplier','scheduleBeneficiary','cancelBeneficiary','activateBeneficiary','approveInvoice','cancelInvoice','setSession','revokeSession','withdraw']) assert.ok(html.includes(`data-action="${name}"`), name);
  assert.match(html, /Document hash/);
  assert.match(html, /No deployment configured/);
});
