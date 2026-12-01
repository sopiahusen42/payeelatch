import { JsonRpcProvider, FetchRequest, Contract } from '../vendor/ethers-6.13.5.min.js';
import { readFile, writeFile, mkdir } from 'node:fs/promises';
import { CHAIN_ID, RPC_URL, TOKEN, normalizeDeployment } from '../core.js';
import { TOKEN_ABI, PAYEELATCH_ABI } from '../abi.js';
import { readSnapshot } from '../client.js';

const request = new FetchRequest(RPC_URL); request.timeout = 15000;
const provider = new JsonRpcProvider(request, CHAIN_ID, { staticNetwork: true, batchMaxCount: 1 });
try {
  const chain = Number(BigInt(await provider.send('eth_chainId', [])));
  const block = await provider.getBlock('latest');
  const token = new Contract(TOKEN, TOKEN_ABI, provider);
  const decimals = Number(await token.decimals({ blockTag: block.number }));
  if (chain !== CHAIN_ID || decimals !== 6) throw Error('Live RPC network/token check failed.');
  let config = null;
  try { config = normalizeDeployment(JSON.parse(await readFile(new URL('../deployment.json', import.meta.url), 'utf8'))); }
  catch (error) { if (error.code !== 'ENOENT') throw error; }
  let snapshot = null;
  if (config) snapshot = await readSnapshot({ provider, token, contract: new Contract(config.address, PAYEELATCH_ABI, provider), address: config.address, records: { suppliers: [], invoices: [] }, operator: config.operator ?? null });
  const result = { kind: 'REAL READ-ONLY PUBLIC RPC PROBE', capturedAt: new Date().toISOString(), rpc: RPC_URL, chainId: chain, block: block.number, token: TOKEN, decimals, configuredContract: config?.address ?? null, contractStatus: config ? 'Verified read-only snapshot' : 'NOT DEPLOYED / NO CONFIG — no contract claim', snapshot };
  const text = JSON.stringify(result, (_, value) => typeof value === 'bigint' ? value.toString() : value, 2);
  await mkdir(new URL('../evidence/', import.meta.url), { recursive: true });
  await writeFile(new URL('../evidence/live-readonly-probe.json', import.meta.url), text + '\n');
  console.log(text);
} finally { provider.destroy(); }
