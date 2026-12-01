# PayeeLatch

**An invoice assistant may execute a payment. It must never decide where the money goes.**

PayeeLatch is an original Aevum Builder Challenge #1 project: a tUSD8 payment wallet that binds approved invoices to a supplier's **beneficiary epoch**. If bank/wallet details change, payment instructions become stale instead of silently following the new address. Beneficiary changes are timelocked; operator sessions are capped, expiring and instantly revocable.

## Why this exists

A supplier email says, “our wallet changed; pay this one.” An automated accounts-payable agent should not treat text as payment authority. PayeeLatch splits responsibilities:

- **Owner:** registers suppliers, approves invoice amount/document hash/expiry, and authorizes limited operator sessions.
- **Operator/assistant:** can execute a previously approved invoice—never change its beneficiary or amount.
- **Contract:** refuses stale beneficiary versions, duplicate/cancelled/expired invoices, and expired/revoked/over-budget sessions.

```text
Human approves supplier + invoice + scoped session
                         │
                         ▼
           operator requests payInvoice(id)
                         │
         cap · expiry · identity epoch · once-only
                         │
                         ▼
           exact tUSD8 transfer + event receipt

Beneficiary rotation → cooling period → new epoch
                                        │
                       old invoices fail closed
```

## Honest implementation status

This repository is being built during the eligible build window. Local tests, E2E transcripts, deployment addresses, and video links are added only after real execution. **No live deployment is claimed until a successful Aevum receipt and explorer readback exist.**

- Target: **QDay Aevum testnet**, chain **44005**.
- RPC: `https://rpc-test.qday.info`.
- Explorer: `https://explorer-test.qday.info`.
- Official tUSD8: `0x456569838f1d43009A91ebA4263147Afd7233483`; `decimals()` returns **6**, verified via RPC.
- SDK status: QDay's official SDK/CLI are not yet published. This app uses standard Solidity and JSON-RPC; it does **not** claim a native ERC-4337, ERC-8004 or post-quantum signature integration.
- Project differs from [Tickrail](https://github.com/sopiahusen42/tickrail): beneficiary-version locking and human-approved accounts payable, not metered HSP settlement. The core code is developed independently for this event.

## Verification status (measured locally)

The current local proof is real and reproducible:

- Solidity: **131 unit/security tests passed**, plus **4 fuzz properties × 256 runs** and **4 stateful invariants × 128 runs / 4,096 calls**; zero failures.
- Local E2E: **2 successful payments**, 15 mined rejection cases, exact three-way token/event/ledger reconciliation, and no-return ERC-20 compatibility. The run uses a fresh loopback Anvil and random local accounts only; its addresses and hashes are not live evidence.
- Resilience drills: a third party activating the timelocked rotation no longer breaks `demo-finish`, and a crash between "payment mined" and "state written" resumes by recovering the payment from the `InvoicePaid` event with **no duplicate payment and no re-registration** (both asserted against live chain state, not just read from source).
- Dashboard: **15 browser/core tests passed**, axe WCAG checks passed at desktop/mobile sizes, and no horizontal overflow at 320/375/390/768 px.
- Live Aevum deployment: **not claimed yet**. The official faucet has a human-managed mainnet-balance and bot-check gate; no bypass or external broadcast has been attempted.


- `agent/` and `script/`: reproducible Anvil E2E and chain-gated deployment tools.
- `web/`: static wallet dashboard; private keys never belong in the frontend.
- `docs/`: threat model, real execution evidence, UX and integration notes.
- `SPEC.md`: explicit API, constraints and acceptance criteria.

Run commands and measured test totals will be finalized with the working implementation, not invented in advance.

## Security boundaries

The owner can withdraw funds or approve malicious instructions; this is not trustless escrow and does not replace verification of a supplier's real identity. Hashes attest to exact document bytes, not truth. A session limits execution; it is not an LLM sandbox. The app stores no invoice PII on chain, only document hashes and pseudonymous supplier IDs. Supplier identity here is an app-local registry, not ERC-8004.

Test tokens only. No real funds are needed for the submitted flow. See `docs/INTEGRATION.md` for the official faucet's eligibility/captcha restrictions and current deployment blockers.

## Event

[Aevum Builder Challenge #1](https://dorahacks.io/hackathon/qday/detail), submissions close **11 December 2026 at 08:00 UTC**. If selected among the top five, **at least one human team member must attend a 3–5 minute live video presentation on 15 December 2026 at 06:00 UTC**; a pre-recorded demo does not replace attendance.

License: MIT.
