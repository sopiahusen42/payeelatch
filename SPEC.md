# PayeeLatch — Aevum entry specification

New project for Aevum Builder Challenge #1, built from scratch in the active Nov16–Dec11 2026 window. Not Tickrail resubmitted.

## Thesis
A supplier changes bank/wallet details; an AI invoice assistant must not blindly pay the replacement. PayeeLatch binds every invoice to a supplier identity and beneficiary epoch. Beneficiary changes wait a cooling-off period, stale invoices fail closed, and a separately revocable capped/expiring operator session executes only the approved invoices. A human funds and controls the wallet; the assistant cannot choose recipients or mint approved invoices.

## Network facts (read from official qday.io/build, starter kit + RPC)
- Aevum chain 44005, https://rpc-test.qday.info, gas 1gwei on initial probe.
- Explorer https://explorer-test.qday.info.
- tUSD8 0x456569838f1d43009A91ebA4263147Afd7233483, decimals()=6 verified RPC.
- QDay SDK not published; use standard Solidity/JSON-RPC, never claim native ERC4337/8004 integration without verifying endpoints/contracts.
- Deadline 2026-12-11 08:00UTC. Top5 requires live human attendance 2026-12-15 06:00UTC, 3–5min video call (cannot replace with prerecorded).
- Prize 800/500/200 USDT. Public code, live testnet, verified source, public video.
- Public builds list hidden/reviewing, buidlsCount=0; cannot infer no competitors from this.

## Contract API (agreed boundary)
`PayeeLatch(address token_, uint64 rotationDelay_)`
Immutable token and rotationDelay; owner immutable deployment sender, no admin backdoor. Simple IERC20 integration supports bool/no-return, rejects transfer failure and reentrancy. Exact balance deltas enforce no fee-on-transfer tokens.
`registerSupplier(bytes32 supplierId, address beneficiary)` owner only, once per ID (nonzero ID/address). Epoch starts 1.
`scheduleBeneficiary(bytes32 supplierId, address beneficiary)` owner only, pending activation timestamp now+delay. Replace pending safely, disallow zero/current.
`cancelBeneficiary(bytes32 supplierId)` owner only removes pending.
`activateBeneficiary(bytes32 supplierId)` anyone after delay, increments epoch, clears pending; old invoice snapshots now unusable.
`approveInvoice(bytes32 invoiceId, bytes32 supplierId, uint256 amount, uint64 expiresAt, bytes32 documentHash)` owner only, nonzero unique id, positive amount, future expiry, nonzero documentHash, captures current beneficiary and epoch. No PII onchain (hash only).
`cancelInvoice(bytes32 invoiceId)` owner only, terminal cancelled (not paid).
`setSession(address operator, uint256 cap, uint64 expiresAt)` owner only, positive cap, future expiry; session generation increments on every replace/revoke; spent resets only with explicit owner grant.
`revokeSession(address operator)` owner only, immediate, generation increments.
`payInvoice(bytes32 invoiceId)` operator, active valid session, checks invoice not paid/cancelled, expiry, beneficiary epoch + address unchanged, balance sufficient, remaining cap. Marks paid, increments session spent, transfers exact token amount atomically, emits receipt.
`withdraw(address to,uint256 amount)` owner only, return exact held token balance, cannot reenter.
Getters: `suppliers(bytes32)` -> (address beneficiary,uint64 epoch,address pendingBeneficiary,uint64 activateAfter); `invoices(bytes32)` -> (bytes32 supplierId,address beneficiary,uint64 epoch,uint256 amount,uint64 expiresAt,bytes32 documentHash,bool paid,bool cancelled); `sessions(address)` -> (uint256 cap,uint256 spent,uint64 expiresAt,uint64 generation,bool active).
Events: supplier registration/rotation scheduled/cancelled/activated; invoice approved/cancelled; session granted/revoked; InvoicePaid(invoiceId,supplierId,operator,beneficiary,amount,documentHash,generation); Withdrawn.
Custom descriptive errors for each failure. Nonpayable. No signatures needed: owner signs actual approval tx; external agent only restricted session address.

## Demo proof
Owner deploys+funds wallet in tUSD8. Register supplier, approve invoices, grant operator capped expiry session. Pay good invoice; demonstrate duplicate rejected, cap bypass rejected, session revoke rejected, changed beneficiary stale invoice rejected after timelock, new approved invoice pays replacement. Three-way audit: exact token balances, event amounts, invoice paid states/session spent. Real local Anvil E2E transcript + live testnet proof separately labelled. Frontend responsive dashboard reads real RPC for public live state and has explicitly labelled deterministic local-scenario display (not fabricated live txs). Best: connect injected wallet for interactive approval/session/supplier controls; don't ever expose deployment/operator keys in web files.
