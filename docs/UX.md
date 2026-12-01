# PayeeLatch operator dashboard

## Delivered artifact

Entry point: `/home/administrator/aevum-payeelatch/web/index.html`.
Static HTML, CSS and native JavaScript modules; no build step, backend, secret, browser wallet key or runtime CDN. `web/vendor/ethers-6.13.5.min.js` is the pinned upstream ethers ES module; its MIT license is alongside it. Serve `web/` over HTTP(S), not `file://` (module and deployment fetch restrictions). Deploy only the static application files plus `vendor/` and the generated `deployment.json`; do not publish `node_modules/`, test fixtures or evidence as alleged live proof.

Primary surface: **Operate**, secondary **Inspect**. The invoice queue and beneficiary inspector are the core composition, not crypto portfolio cards. Evergreen/ivory/lime palette, restrained type and tabular amounts, explicit warnings and role badges. Mobile has a complete two-column navigation menu, stacked queue/inspector and 44px form controls. Reduced-motion, keyboard focus, semantic labels, native dialogs and live error messages are included. No invented balances, activity, throughput or security statistics.

## Deployment handoff

The parent must create `web/deployment.json` **after real deployment**. No deployment file has been fabricated. The application fetches exactly `./deployment.json`, relative to `app.js`, with `cache: no-store`. A 404 or JSON `null` is an explicit **No deployment configured / NOT LIVE** state. Invalid JSON, invalid address, wrong chain, missing bytecode, token mismatch or a failed state read lock every write.

Canonical shape (replace the placeholder with the actual deployed address):

```json
{
  "chainId": 44005,
  "address": "ACTUAL_DEPLOYED_CONTRACT_ADDRESS",
  "token": "0x456569838f1d43009A91ebA4263147Afd7233483",
  "operator": "OPTIONAL_REAL_PUBLIC_OPERATOR_ADDRESS",
  "suppliers": [
    { "label": "Northstar Studio", "id": "ACTUAL_BYTES32_SUPPLIER_ID" }
  ],
  "invoices": [
    { "label": "INV-2026-014", "id": "ACTUAL_BYTES32_INVOICE_ID" }
  ]
}
```

Optional fields can be omitted completely. Address aliases supported: `latch` (and `chain_id`) to consume `script/aevum.py` output, `payeeLatch`, `payeeLatchAddress`, `contractAddress`, and `contracts.PayeeLatch` as an address or `{address}`. Optional `abi` supplies additional custom errors only; stable methods cannot be overridden by config. The manually maintained ABI matches `SPEC.md`; current contract custom errors are included.

Record arrays accept strings (original exact label or bytes32) or `{id,label}`. `records.suppliers` and `records.invoices` are also accepted. Seed IDs are merged into a deployment-scoped localStorage watchlist; labels are never interpreted as HTML. With no seeds, click **Track invoice / Track supplier**. The parent should include the real public demo IDs so a new browser immediately sees the real onchain scenario. Local watchlists are not a claim to enumerate every contract record. The activity view is explicitly only this page session, not reconstructed global history.

## Real reads and transaction boundary

- Fixed Aevum chain **44005**, RPC `https://rpc-test.qday.info`, explorer `https://explorer-test.qday.info`, tUSD8 `0x456569838f1d43009A91ebA4263147Afd7233483`, six decimals.
- Every refresh verifies `eth_chainId`, latest block, contract bytecode, `owner()`, `token()`, token decimals and treasury `balanceOf(contract)`.
- Supplier, invoice and operator session mappings are read at the **same actual block number**. Suppliers referenced by tracked invoices are automatically read even if not separately tracked.
- The inspector checks approved/unpaid state, beneficiary address + epoch match, invoice expiry, connected operator session + expiry, remaining cap and treasury funding. A pending rotation is shown separately. Contract execution remains authoritative.
- Snapshots older than 60 seconds are marked stale and writes disabled. Refresh is explicit to avoid a surprise continuous RPC workload. Before signing, state is refreshed and the exact transaction runs `staticCall` with the connected signer.
- All owner functions are implemented: register supplier; schedule/cancel/activate beneficiary; approve/cancel invoice; set/revoke session; withdraw. Activation is permissionless after delay. Operator payment is only the selected invoice, never arbitrary recipient/amount inputs.
- Wallet connection uses injected EIP-1193. It switches to Aevum or adds it with native gas currency **tQDAY (18 decimals)** and then verifies the actual chain. No account/private-key input exists. A review dialog shows contract, account and exact action parameters before wallet interaction.
- The session inspector can read another address without replacing the connected account's payment authority. The actual signing account must still match at submission.
- A transaction is pending only after a real wallet response supplies a hash. Confirmation is only after `wait(1)` returns a successful receipt. Explorer links appear **only for a real successful receipt**, never for a fabricated ID. Simulation rejection, wallet rejection, revert names and raw unknown revert data are rendered as text. No fake success falls back from an RPC error.

## Privacy and limits

Labels are exact UTF-8 strings hashed with keccak256; alternatively full bytes32 IDs are preserved. Hex-looking malformed IDs fail validation rather than silently being re-hashed. Local labels remain in localStorage, scoped by chain + deployed contract, and are conveniences rather than verified supplier identity.

Amounts use BigInt six-decimal parsing, no floating-point token arithmetic; scientific notation, commas, zero/negative amounts and excess precision are rejected. Expiry inputs use the browser's local time and are compared to the verified block time plus elapsed seconds. Final contract time/limits are authoritative.

Document upload is **local keccak256 hashing only**, max 25 MB. Nothing is uploaded; the onchain field is a nonzero document hash, not invoice contents, PII or an unencrypted link. Hashes are commitments and not proof that a document is confidential. There is no claim of ERC-8004 identity, ERC-4337 integration, a paymaster, audited production security or reserved treasury liquidity.

Treasury funding is a normal external tUSD8 transfer to the verified contract address, not a custom deposit function. The owner can copy that verified address. Gas remains in the signing wallet; withdrawal is explicit owner-only token movement.

## Verification and exact commands

From `/home/administrator/aevum-payeelatch/web`:

```sh
npm ci
npm test
npm run check
npx playwright install chromium
npm run test:browser
npm run probe
```

Browser dependencies are dev-only. `npm test` is plain Node with vendored ethers, no DOM packages needed for core tests. `npm run test:all` adds real headless Chromium browser tests and axe checks. This Ubuntu 26.04 environment required the supported browser-build override:

```sh
PLAYWRIGHT_HOST_PLATFORM_OVERRIDE=ubuntu24.04-x64 npx playwright install chromium
PLAYWRIGHT_HOST_PLATFORM_OVERRIDE=ubuntu24.04-x64 npm run test:all
```

Tests create a loopback static server inside their own process and close it afterward. No long-lived service is started. The system npm 12 / Node 22.22.1 pairing prints an npm engine warning; Node test commands themselves pass.

TDD evidence: the exact amount helper, fail-closed payment gates, deployment normalization, expiry/error explanation, local IDs, block-pinned read client and receipt lifecycle each had an observed failing test before implementation. Browser regressions reproduced session-inspection overwrite, stale inspector after deployment removal, low-contrast secondary text and 320px navigation overflow before fixing them.

Browser fixture RPC/wallet responses are deterministic and **not live transactions**. They test decoded invoice/supplier epochs, each owner review, operator invoice review, network add/switch, no-wallet and revert paths, XSS-safe labels, persistence, session separation and full state clearing. Screenshots containing fixture records have `NOT-LIVE` in the filename. No screenshot of fixture state is onchain proof.

Real read-only public RPC probe: `web/evidence/live-readonly-probe.json`. At capture it verified chain 44005, block **4636620**, and token decimals **6**. No deployment config existed, so it explicitly records `configuredContract: null`; no deployed contract or live payment is claimed. The parent must run the probe again after creating deployment.json, and perform wallet-signing/live-payment acceptance itself.

Screenshots from actual Chromium rendering:

- `web/evidence/desktop-undeployed.png`
- `web/evidence/mobile-undeployed.png`
- `web/evidence/desktop-safety-fixture-NOT-LIVE.png`

The undeployed desktop and mobile pages pass axe WCAG 2 A/AA + 2.1 AA checks (including measured contrast). Horizontal document overflow is tested at 320, 375, 390 and 768px; desktop is rendered at 1440px. No page JavaScript errors were captured in basic and stale-beneficiary flows. Automated checks are not a complete accessibility audit.

Design self-audit: **0/10 compositional slop tells** after review; no gradients, feature-tile dashboard, accent rails, blur-backed cards, invented monument statistics, icon toppers or marketing hero. Typography deliberately uses the platform's business UI family with mono only for identifiers; no external font dependency.

## Remaining acceptance owned by parent

1. Generate the real deployment config with real public supplier/invoice IDs, then refresh.
2. Host only static runtime assets and deployment.json publicly over HTTPS.
3. Connect the real owner/operator wallet and exercise signed operations on Aevum. This implementation has not signed transactions or accessed private keys.
4. Record actual receipt links and live security scenarios; distinguish headless fixture screenshots from live evidence.
