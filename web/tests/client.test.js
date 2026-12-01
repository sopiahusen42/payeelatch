import test from 'node:test';
import assert from 'node:assert/strict';
let client;
try { client = await import('../client.js'); } catch {}

const supplierId = '0x' + '11'.repeat(32);
const invoiceId = '0x' + '22'.repeat(32);
const address = '0x' + '33'.repeat(20);
const beneficiary = '0x' + '44'.repeat(20);
const zero = '0x' + '00'.repeat(20);
const deps = () => ({
  address, operator: address,
  records: { suppliers: [], invoices: [{ id: invoiceId, label: 'INV-1' }] },
  provider: { send: async () => '0xabe5', getBlock: async () => ({ number: 100, timestamp: 1500 }), getCode: async () => '0x6000' },
  contract: {
    owner: async () => address, token: async () => '0x456569838f1d43009A91ebA4263147Afd7233483', rotationDelay: async () => 60n,
    invoices: async (id, options) => { assert.equal(id, invoiceId); assert.equal(options.blockTag, 100); return [supplierId, beneficiary, 1n, 1000000n, 2000n, supplierId, false, false]; },
    suppliers: async (id, options) => { assert.equal(id, supplierId); assert.equal(options.blockTag, 100); return [beneficiary, 1n, zero, 0n]; },
    sessions: async () => [5000000n, 1000000n, 2000n, 2n, true],
  },
  token: { decimals: async () => 6n, balanceOf: async () => 5000000n },
});

test('snapshot verifies network and bytecode then reads all safety state at one real block', async () => {
  assert.equal(typeof client?.readSnapshot, 'function', 'readSnapshot is not implemented');
  const result = await client.readSnapshot(deps());
  assert.equal(result.block, 100);
  assert.equal(result.timestamp, 1500);
  assert.equal(result.invoices[invoiceId].supplierId, supplierId);
  assert.equal(result.suppliers[supplierId].beneficiary, beneficiary);
  assert.equal(result.session.generation, 2n);
  assert.equal(result.balance, 5000000n);
  const badChain = deps(); badChain.provider.send = async () => '0x1';
  await assert.rejects(client.readSnapshot(badChain), /44005/);
  const noCode = deps(); noCode.provider.getCode = async () => '0x';
  await assert.rejects(client.readSnapshot(noCode), /contract/i);
  const badToken = deps(); badToken.token.decimals = async () => 18n;
  await assert.rejects(client.readSnapshot(badToken), /decimal/i);
  const partial = deps(); partial.contract.suppliers = async () => { throw Error('RPC failed'); };
  await assert.rejects(client.readSnapshot(partial), /RPC failed/);
});

test('transaction submission simulates first and confirms only an actual successful receipt', async () => {
  assert.equal(typeof client?.submitTransaction, 'function', 'submitTransaction is not implemented');
  const events = [];
  let simulated = false;
  const method = Object.assign(async value => { assert.equal(simulated, true); assert.equal(value, invoiceId); return { hash: '0xabc', wait: async () => ({ status: 1, hash: '0xabc', blockNumber: 123 }) }; }, { staticCall: async () => { simulated = true; } });
  const receipt = await client.submitTransaction({ contract: { payInvoice: method }, method: 'payInvoice', args: [invoiceId], onState: state => events.push(state) });
  assert.equal(receipt.blockNumber, 123);
  assert.deepEqual(events.map(e => e.status), ['simulating', 'signing', 'pending', 'confirmed']);
  assert.equal(events[2].hash, '0xabc');
  let sent = false;
  const blocked = Object.assign(async () => { sent = true; }, { staticCall: async () => { throw Error('SessionExpired'); } });
  await assert.rejects(client.submitTransaction({ contract: { payInvoice: blocked }, method: 'payInvoice', args: [] }), /SessionExpired/);
  assert.equal(sent, false);
  const reverted = Object.assign(async () => ({ hash: '0xdef', wait: async () => ({ status: 0, blockNumber: 124 }) }), { staticCall: async () => {} });
  await assert.rejects(client.submitTransaction({ contract: { payInvoice: reverted }, method: 'payInvoice', args: [] }), /reverted/i);
});
