# Threat model and validation plan

## Trust boundary

PayeeLatch is a single-owner tUSD8 business payment wallet. A restricted operator may execute approved instructions but may not create their authority. The owner remains trusted for supplier identity checks and invoice approvals. The beneficiary rotation cooling period gives the owner time to cancel a detected change; it does not prove ownership of a real-world supplier or alert a human by itself.

## Threats

- **T1: Invoice email/prompt injection changes destination.** Invoice approval snapshots address+supplier epoch. Operator only supplies invoice ID. No arbitrary execute(), call target, amount or recipient parameter.
- **T2: Supplier destination changes after approval.** Timelocked rotation increments epoch. Previous invoices fail closed and require cancellation/new approval. Scheduling alone leaves current epoch active; owner must revoke operator/cancel invoices immediately if fraud suspected.
- **T3: Captured invoice replays.** Paid/cancelled state checked before transfer; unique IDs cannot be reused.
- **T4: Compromised operator drains funds.** Only owner-approved invoices, active session cap, spent accounting, expiry, immediate revocation. Owner can deliberately replace a session and reset its budget; replacement is an owner action, not a bypass available to the operator.
- **T5: Invoice approval races its cancellation/beneficiary change.** EVM transaction order is definitive. Revocation/cancellation not yet mined cannot stop an earlier payment. UI must show pending versus confirmed separately.
- **T6: Nonstandard ERC20 returns false/no data or reenters.** Safe transfer handling and reentrancy guard; exact token balance deltas reject fee-on-transfer behavior. Target token is fixed at deployment.
- **T7: Insufficient balance or failed token transfer corrupts ledger.** Whole transaction reverts atomically, including paid/spent updates. Events only prove completed state after successful receipt.
- **T8: Approval leaks sensitive invoice data.** Only document hash and pseudonymous identifiers on chain. Hashes of predictable/private documents can still be guessed; no confidential data or raw invoice text should be sent on chain.
- **T9: Frontend malicious or wrong chain.** Verify chain44005 and expected deployment token/owner, use wallet review, no private keys in frontend, tx link only from provider-returned transaction hash, require successful mined receipt before success status.
- **T10: Misrepresented sponsor capabilities.** App-local supplier registry, no claim of deployed native ERC8004/4337/paymaster/PQC. Standard EVM integration only; testnet tUSD8 is not real money.

## Proof strategy

1. Unit tests for every guard and state transition, fuzzed budget/accounting boundaries where feasible.
2. Real Anvil E2E deploys actual Solidity and ERC20 fixture, broadcasts transactions, reconciles invoice ledger + emitted payment events + beneficiary balance deltas.
3. Live Aevum run separately requires actual gas/token funding and public receipts. Local success cannot stand in for live deployment.
4. Browser checks cover mobile overflow, keyboard accessibility, labels, status changes, and visible transaction-error handling. Unit tests cover deterministic amount/address/error logic.
5. Independent source review before release, plus secret scan and CI. This is an engineering validation package, not a formal audit.
