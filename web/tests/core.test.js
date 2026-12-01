import test from 'node:test';
import assert from 'node:assert/strict';

// Dynamic import keeps a missing implementation an explicit RED assertion.
let core;
try { core = await import('../core.js'); } catch {}

test('amounts parse to exact six-decimal token units without floating point', () => {
  assert.equal(typeof core?.parseAmount, 'function', 'parseAmount is not implemented');
  assert.equal(core.parseAmount('1250.000001'), 1250000001n);
  assert.equal(core.parseAmount('0.000001'), 1n);
  assert.equal(core.parseAmount(' 25.40 '), 25400000n);
  assert.equal(core.formatAmount(1250000001n), '1,250.000001');
  for (const input of ['', '0', '-1', '1.0000001', '1e3', 'NaN', '1,000', '.5']) {
    assert.throws(() => core.parseAmount(input), /amount|decimal|positive/i, input);
  }
  assert.equal(core.formatAmount(null), '—');
});

const fixture = () => ({
  invoice: { supplierId: '0xabc', beneficiary: '0xBEEF', epoch: 1n, amount: 1000000n, expiresAt: 2000n, paid: false, cancelled: false },
  supplier: { beneficiary: '0xbeef', epoch: 1n },
  session: { cap: 5000000n, spent: 0n, expiresAt: 2000n, active: true },
  balance: 5000000n, now: 1000,
});

test('payment gates fail closed for stale, unknown, terminal, expired and capped invoices', () => {
  assert.equal(typeof core?.paymentGates, 'function', 'paymentGates is not implemented');
  assert.equal(core.paymentGates(fixture()).every(g => g.ok), true);
  const scenarios = [
    ['invoice', { paid: true }, 'invoice'], ['invoice', { cancelled: true }, 'invoice'],
    ['invoice', { expiresAt: 1000n }, 'expiry'], ['supplier', { epoch: 2n }, 'beneficiary'],
    ['supplier', { beneficiary: '0x1234' }, 'beneficiary'],
    ['session', { active: false }, 'session'], ['session', { expiresAt: 1000n }, 'session'],
    ['session', { spent: 4500000n }, 'cap'],
  ];
  for (const [key, change, gate] of scenarios) {
    const state = fixture(); Object.assign(state[key], change);
    assert.equal(core.paymentGates(state).find(g => g.id === gate).ok, false, gate);
  }
  assert.equal(core.paymentGates({ ...fixture(), balance: 0n }).find(g => g.id === 'balance').ok, false);
  assert.equal(core.paymentGates({ now: 1000 }).some(g => g.ok), false);
  assert.equal(core.invoiceStatus(fixture().invoice, fixture().supplier, 1000), 'Ready');
  assert.equal(core.invoiceStatus(fixture().invoice, { ...fixture().supplier, epoch: 2n }, 1000), 'Beneficiary changed');
  assert.equal(core.invoiceStatus(null, null, 1000), 'Not found');
});

test('deployment config is explicit, fixed to Aevum and rejects malformed addresses', () => {
  assert.equal(typeof core?.normalizeDeployment, 'function', 'normalizeDeployment is not implemented');
  assert.equal(core.normalizeDeployment(null), null);
  const address = '0x1111111111111111111111111111111111111111';
  assert.equal(core.normalizeDeployment({ address, chainId: 44005 }).address, address);
  assert.equal(core.normalizeDeployment({ payeeLatch: address }).address, address);
  assert.equal(core.normalizeDeployment({ latch: address, chain_id: 44005 }).address, address);
  assert.throws(() => core.normalizeDeployment({ latch: address, chain_id: 1 }), /44005/);
  assert.equal(core.normalizeDeployment({ contracts: { PayeeLatch: { address } } }).address, address);
  assert.throws(() => core.normalizeDeployment({ address, chainId: 1 }), /44005/);
  assert.throws(() => core.normalizeDeployment({ address: '0xbad' }), /address/i);
  assert.throws(() => core.normalizeDeployment({ address: core.ZERO_ADDRESS }), /address/i);
  assert.throws(() => core.normalizeDeployment({ address, token: address }), /tUSD8/);
  assert.throws(() => core.normalizeDeployment({ foo: 'bar' }), /address/i);
});

test('expiry validation and revert explanations preserve real errors', () => {
  assert.equal(typeof core?.parseExpiry, 'function', 'parseExpiry is not implemented');
  assert.equal(core.parseExpiry('2030-01-01T00:00:00Z', 1000), 1893456000n);
  assert.throws(() => core.parseExpiry('bad date', 1000), /expiry/i);
  assert.throws(() => core.parseExpiry('1970-01-01T00:00:01Z', 1000), /future/i);
  assert.match(core.explainError({ code: 4001 }), /rejected/i);
  assert.match(core.explainError({ info: { error: { message: 'execution reverted: SessionExpired' } } }), /SessionExpired/);
  assert.match(core.explainError({ data: '0xdeadbeef', shortMessage: 'execution reverted' }), /0xdeadbeef/);
  assert.match(core.explainError(new Error('RPC unavailable')), /RPC unavailable/);
  assert.match(core.explainError({ data: '0x12345678' }, { parseError: () => ({ name: 'SessionCapExceeded', args: [10n] }) }), /SessionCapExceeded\(10\)/);
});

test('record IDs hash UTF-8 labels or preserve explicit bytes32, with safe local persistence', () => {
  assert.equal(typeof core?.resolveId, 'function', 'resolveId is not implemented');
  const hash = '0x' + 'ab'.repeat(32);
  assert.deepEqual(core.resolveId('INV-001', label => { assert.equal(label, 'INV-001'); return hash; }), { id: hash, label: 'INV-001' });
  assert.deepEqual(core.resolveId(hash, () => { throw Error('do not hash bytes32'); }), { id: hash, label: hash });
  assert.throws(() => core.resolveId('0xbad', () => hash), /bytes32/i);
  assert.throws(() => core.resolveId('', () => hash), /label/i);
  assert.throws(() => core.resolveId(core.ZERO_HASH, () => hash), /zero/i);
  assert.deepEqual(core.readRecords('broken'), { suppliers: [], invoices: [] });
  assert.deepEqual(core.readRecords(JSON.stringify({ suppliers: [{ id: hash, label: '<script>' }, { id: hash, label: 'duplicate' }], invoices: [{ id: 'bad' }] })), { suppliers: [{ id: hash, label: '<script>' }], invoices: [] });
});
