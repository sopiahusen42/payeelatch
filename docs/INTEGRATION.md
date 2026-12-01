# Aevum integration facts and blockers

## Primary sources

- https://qday.io/builder-challenge
- https://qday.io/build
- https://dorahacks.io/hackathon/qday/detail
- Official starter kit https://drive.google.com/file/d/1QvkDX_lgbnKh4wZHc-gWMpWsn8YdHCOu/view (saved under research/starter-kit.pdf)
- https://wiki.qday.info/Knowledge/technical/developer-guide/network-configuration
- https://wiki.qday.info/Knowledge/reference/tokens
- https://wiki.qday.info/Knowledge/technical/developer-guide/getting-started/

## Live read-only checks

RPC eth_chainId -> 0xabe5 (44005). eth_gasPrice -> 0x3b9aca00 (1 gwei). Official tUSD8 decimals -> 6. Explorer metadata identifies tUSD8 as an unverified EIP1967 proxy at 0x456569838f1d43009A91ebA4263147Afd7233483 with implementation 0xD6bE708F41b07b2F4A7B48889b8e16626e317597. We do not assert support for token permit/authorization methods. PayeeLatch uses standard ERC20 transfers from its own funded balance.

## Faucet

Official https://faucet.qday.info/en UI FAQ says a claim provides 5 test tQDAY, once every 24h per recipient. Gasless server broadcast after bot check. Recipient must hold Ethereum MAINNET balance of about 0.0001 ETH OR 1 USDT OR 1 USDC. This is a faucet eligibility rule, not a fee, and tokens remain in the recipient's wallet. Do not ask user to pay a fee to faucet. A connected wallet populates the address but faucet FAQ says no signing required. We have not bypassed this restriction or bot check.

Existing HSK deployer balance on Aevum was read as zero; its key is not reused or exposed here. A dedicated testnet key will be created only for Aevum, gitignored with 0600 permissions. Until test tQDAY and tUSD8 are available, a public live deployment remains BLOCKED, not complete. Use local Anvil demonstration in the interim, explicitly labelled.

## Registration

Account known as sopiahusen42, portfolio https://github.com/sopiahusen42/tickrail. Aevum hacker-registration form requires self-reported developer experience: hobbyist/junior/mid/senior. No answer has been provided; an instruction to build autonomously is not a statement of career history. Leave the field uncommitted. Determine whether build submission independently registers the hacker before treating this as a hard submission blocker. Do not claim registered based on login or filled form.

## Competitors

The public Aevum Builds tab reads 'The organizer is reviewing Builds. This may take a while. Check back later.' Public event state reported buidlsCount=0. No visible projects can be enumerated or compared, so the gap analysis is necessarily limited. This is not proof of zero submissions. Novelty choice is based on sponsor judging criteria and payment fraud failure mode, not an invented competitor count.

## Demo attendance

Organizer FAQ explicitly says no prerecorded substitution for top-five live Demo Day. Human attendance 2026-12-15 06:00 UTC is a real dependency. An agent can prepare presentation, not promise a human will attend.
