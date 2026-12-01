import { CHAIN_ID, TOKEN, ZERO_HASH } from './core.js';

export async function submitTransaction({ contract, method, args, onState = () => {} }) {
  onState({ status: 'simulating' });
  await contract[method].staticCall(...args);
  onState({ status: 'signing' });
  const tx = await contract[method](...args);
  onState({ status: 'pending', hash: tx.hash });
  let receipt;
  try { receipt = await tx.wait(1); }
  catch (error) {
    if (error.code === 'TRANSACTION_REPLACED' && !error.cancelled && error.receipt) receipt = error.receipt;
    else throw error;
  }
  if (!receipt || Number(receipt.status) !== 1) throw new Error('Transaction reverted or receipt was not confirmed.');
  onState({ status: 'confirmed', hash: receipt.hash, blockNumber: receipt.blockNumber });
  return receipt;
}

export async function readSnapshot({ provider, contract, token, address, records, operator }) {
  const chain = Number(BigInt(await provider.send('eth_chainId', [])));
  if (chain !== CHAIN_ID) throw new Error('Read-only RPC is not Aevum chain 44005.');
  const block = await provider.getBlock('latest');
  if (!block) throw new Error('RPC returned no latest block.');
  const options = { blockTag: block.number };
  const [code, owner, actualToken, decimals, delay, balance, sessionRaw] = await Promise.all([
    provider.getCode(address, block.number), contract.owner(options), contract.token(options),
    token.decimals(options), contract.rotationDelay(options), token.balanceOf(address, options),
    operator ? contract.sessions(operator, options) : null,
  ]);
  if (code === '0x' || !code) throw new Error('No contract bytecode exists at the configured address.');
  if (actualToken.toLowerCase() !== TOKEN.toLowerCase()) throw new Error('Contract token is not the expected tUSD8 token.');
  if (Number(decimals) !== 6) throw new Error('Unexpected token decimals; expected 6.');
  const invoices = Object.fromEntries(await Promise.all(records.invoices.map(async ({ id }) => {
    const r = await contract.invoices(id, options);
    return [id, { supplierId: r[0], beneficiary: r[1], epoch: r[2], amount: r[3], expiresAt: r[4], documentHash: r[5], paid: r[6], cancelled: r[7] }];
  })));
  const ids = [...new Set([...records.suppliers.map(r => r.id), ...Object.values(invoices).map(r => r.supplierId).filter(id => id !== ZERO_HASH)])];
  const suppliers = Object.fromEntries(await Promise.all(ids.map(async id => {
    const r = await contract.suppliers(id, options);
    return [id, { beneficiary: r[0], epoch: r[1], pendingBeneficiary: r[2], activateAfter: r[3] }];
  })));
  const session = sessionRaw ? { cap: sessionRaw[0], spent: sessionRaw[1], expiresAt: sessionRaw[2], generation: sessionRaw[3], active: sessionRaw[4] } : null;
  return { block: block.number, timestamp: block.timestamp, fetchedAt: Date.now(), owner, delay, balance, invoices, suppliers, session, operator };
}
