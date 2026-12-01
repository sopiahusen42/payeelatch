# Local proof and opt-in Aevum scripts

## Local E2E (no external writes)

From the repository root, after the contract agent's `forge build --root contracts`:

```sh
python -m pip install -r requirements.txt
python agent/e2e.py
python -m unittest discover -s tests -v
```

Tested interpreter on this host:
`/home/administrator/hsk-hackathon/.venv/bin/python` (web3 8.0.0).
Install Foundry (`anvil`, `forge`) separately. The driver automatically builds its
independent test-only token fixtures under `script/fixtures/`; it does not change
or build the production contract source. Expected production artifact:
`contracts/out/PayeeLatch.sol/PayeeLatch.json`.

The runner boots **its own** loopback-only Anvil on an ephemeral port, chain 44005,
uses random in-process accounts funded via local RPC, and terminates that process
in `finally` on success, exception, SIGINT, or SIGTERM. It never uses a live wallet,
prints keys, writes mnemonic files, or talks to the external testnet. The scenario
is reproducible; addresses and transaction hashes intentionally vary on each run.
Do not describe ephemeral local addresses as a live deployment.

Evidence overwritten by each actual run:

- `docs/E2E_TRANSCRIPT.txt`: actual scenario output and final JSON line.
- `docs/E2E_TRANSCRIPT.json`: structured result, payment receipts and deployment/code hashes.
- `docs/local-e2e.json`: identical explicit local deployment-proof alias.

A failed run exits nonzero and writes `status: failed`, never a substitute success.
The standard-token scenario reconciles InvoicePaid amounts and all fields against
invoice ledger, per-session spent deltas, wallet debits and beneficiary credits.
It mines reverted attack transactions and asserts no logs or tracked state changes:
duplicate, cap, revoke, stale epoch after delayed rotation, cancelled/expired invoice,
expired session, owner authorization, unknown invoice, invalid parameters, unknown
selector, truncated ABI and nonpayable value. A separate deployment exercises a
nonstandard token with no ABI return value; the main fixture returns bool.

## Read-only testnet preflight

```sh
python script/aevum.py preflight
python script/aevum.py preflight --address 0xYOUR_PUBLIC_ADDRESS
```

Only chain/token/balance/gas/code reads; no key required, no wallet signing and no
broadcast. The default RPC is `https://rpc-test.qday.info`; chain ID must read 44005
and the official tUSD8 token must have code and six decimals. Supplying a different
RPC is an explicit trust choice: never use an untrusted endpoint with real funds.

## Opt-in testnet deployment (not executed by this project build)

Funding remains a human dependency. Official faucet eligibility and bot checks
must not be bypassed. No faucet automation is included. Use new testnet-only keys;
never reuse production keys. Place owner/operator hex keys in `.secrets/` by a
secure local mechanism, never CLI arguments, screenshots, chat, or web frontend.
Key files must be untracked and gitignored, non-symlink regular files owned by the
current user with mode `0600`. `.secrets/` is already ignored. Keys are read only
inside the Python process; signed transactions, not keys, are sent to RPC.

The deploy command **will spend testnet gas** only with both explicit flags:

```sh
python script/aevum.py deploy --broadcast --chain-id 44005 \
  --key-file .secrets/aevum-owner.key --rotation-delay 3600 \
  --output docs/E2E_TRANSCRIPT_TESTNET_DEPLOY.json
```

It pins official tUSD8 `0x456569838f1d43009A91ebA4263147Afd7233483`, signs locally,
checks gas-price ceiling and funds, waits for receipt, then reads deployed code,
owner, token and delay back before recording success. The default gas-price ceiling
is 5 gwei (`--max-gas-price-wei`). The helper never deploys a mock token to testnet.

## Two-phase testnet demo (not executed)

Owner needs official tUSD8 for two payments; operator needs its own testnet gas.
These commands intentionally move tokens to the beneficiaries you specify. Choose
addresses you control and a small raw amount (e.g. `10000` = 0.01 six-decimal token).
A live demo is stateful but resumable: every stage is recorded atomically in the
`--state` file after it completes, and rerunning the same command re-derives any
missing payment from the on-chain `InvoicePaid` event instead of paying twice.
If a run dies after broadcasting but before it could write the state file, rerun
the same command: the payment is recovered from logs, the funding stage is skipped
(never topped up again), and the supplier epoch is re-checked. `demo-finish` also
tolerates anyone else activating the timelocked rotation first, as long as the
delay has elapsed.

```sh
python script/aevum.py demo-start --broadcast --chain-id 44005 \
  --key-file .secrets/aevum-owner.key --operator-key-file .secrets/aevum-operator.key \
  --latch 0xDEPLOYED_LATCH --beneficiary 0xCONTROLLED_OLD --new-beneficiary 0xCONTROLLED_NEW \
  --amount-raw 10000 --state docs/E2E_TRANSCRIPT_TESTNET_DEMO.json
```

This funds the latch, registers a unique supplier, approves invoices, pays the good
invoice, proves duplicate/cap/revoke rejection using read-only `eth_call`, revokes
the session and schedules rotation. `rotation-pending-not-complete` is **not** a
completed demo. No `evm_increaseTime` exists in live scripts. Wait until the returned
`activate_after` actually passes, then:

```sh
python script/aevum.py demo-finish --broadcast --chain-id 44005 \
  --key-file .secrets/aevum-owner.key --operator-key-file .secrets/aevum-operator.key \
  --latch 0xDEPLOYED_LATCH --state docs/E2E_TRANSCRIPT_TESTNET_DEMO.json
```

The finish phase activates rotation, grants a fresh session, checks stale invoice
rejection, approves and pays the new-beneficiary invoice, verifies receipt/ledger/
token deltas and revokes the operator again. On failure, prior broadcast writes
cannot be rolled back; the command exits nonzero and does not claim completion.
A local proof and read-only RPC probe do **not** establish live deployment or demo.
