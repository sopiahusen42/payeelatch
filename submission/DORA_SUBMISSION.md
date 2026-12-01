# DoraHacks submission draft — NOT YET SUBMITTED

## Name
PayeeLatch

## Tagline
An invoice assistant may execute a payment. It must never decide where the money goes.

## Short description
A tUSD8 accounts-payable wallet for Aevum that binds every approved invoice to a supplier beneficiary version. Timelocked address rotation invalidates stale approvals, while capped, expiring, revocable operator sessions constrain automated execution.

## Problem
Supplier payment-detail changes are a dangerous boundary for automated accounts payable. A convincing document or prompt can ask an agent to substitute an address. Even legitimate supplier rotation can silently redirect an old approval if identity records are read only at execution time.

## Solution
PayeeLatch treats beneficiary changes as explicit version transitions, not editable text. The human owner approves invoice ID, supplier ID, token amount, document hash and expiry. Approval captures the supplier's current beneficiary and epoch. A restricted operator can only execute that exact instruction. If the beneficiary changes, the old invoice fails closed and needs a fresh owner approval.

The owner controls a session cap and expiry and may revoke the operator immediately. A cooling period makes supplier rotation visible before activation. Exact ERC20 transfer/balance checks, duplicate prevention, and atomic ledger updates provide a verifiable payment receipt.

## Distinct contribution
This is an original application written for the Aevum build window, not Tickrail rebranded. Tickrail focuses on metered HSP settlement. PayeeLatch focuses on accounts-payable destination integrity and beneficiary rotation invalidation.

## Platform integration
Standard EVM Solidity contracts, official Aevum testnet chain44005, official six-decimal tUSD8. App-local supplier identity registry, not ERC8004. No unsupported claim of native ERC4337/paymaster/PQC integration. Sponsor SDK is not yet publicly published; standard Foundry and JSON-RPC are used.

## Evidence links
Code repository: https://github.com/sopiahusen42/payeelatch

Live contract, verified source, public demo video and CI proof are intentionally omitted until verified. Do not submit this draft with evidence missing. Local E2E results must be labelled local; no synthetic live transaction hashes.

## Security caveats
The owner remains trusted to verify supplier identity and invoice contents. A document hash proves bytes, not truth. Revocation only takes effect when mined. No real funds, invoice PII or private keys in the demo. Frontend never signs with server-held keys.

## Event checklist
- Public source + reproducible tests/E2E
- Official Aevum deployment and verified source
- Working demo / Docker and public demo video
- Registration personal-experience response must be provided by user, not invented
- User needs to attend live 3–5min video call 15 Dec2026 06:00UTC if top5; prerecorded video cannot replace this
