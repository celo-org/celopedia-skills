# Celopedia Skill

The comprehensive skill for building on Celo. Ecosystem intelligence, developer tools, DeFi protocols, MiniPay integration, AI agent infrastructure, governance, grants, and verified contract addresses — all in one install.

The repo ships two skills: **Celopedia** (`skills/celopedia-skill/`, the protocol, MiniPay, agent and contract references) and **Celopedia Growth** (`skills/celopedia-growth-skill/`, the builder toolkit for after the code works: design, comms, go-to-market, referrals, analytics, business model, SEO, dev methodology, brand). They are split because the Claude plugin directory caps a plugin's text at 500 KiB; `npx skills add` installs both.

## Install

For Codex and OpenClaw (installs both skills to `.agents/skills/`):

```bash
npx skills add celo-org/celopedia-skills
```

### Claude Code

Claude Code only discovers skills under `.claude/skills/` (project) or
`~/.claude/skills/` (user), so `npx skills add` alone is not enough.
Pick one of:

**Option A — symlink (keeps `.agents/` as the source of truth, recommended on macOS/Linux):**

```bash
npx skills add celo-org/celopedia-skills
mkdir -p .claude
ln -s ../.agents/skills .claude/skills
```

**Option B — install directly under `.claude/skills/`:**

```bash
mkdir -p .claude/skills
git clone --depth 1 https://github.com/celo-org/celopedia-skills.git /tmp/celopedia
cp -r /tmp/celopedia/skills/celopedia-skill /tmp/celopedia/skills/celopedia-growth-skill .claude/skills/
rm -rf /tmp/celopedia
```

Restart Claude Code after installing — creating a new top-level `.claude/`
directory mid-session is not picked up live. Verify with `/skills` or by
asking "what skills are available?".

## What it does

### Ecosystem Intelligence
Search 6,300+ crypto products via The Grid, find competitors, analyze vertical saturation, and discover what's deployed on Celo vs other EVM chains.

### Builder Assistant
Foundry/Hardhat configs for Celo, fee abstraction implementation, SDK selection guide (Viem, Wagmi, ContractKit, Thirdweb), deployment and verification workflows, and ERC-8021 attribution tags for impact tracking.

### DeFi Reference
Deep protocol reference for Uniswap V3/V4, Aave V3, Carbon DeFi, Morpho Blue, Mento stablecoins, stCELO, Velodrome, and Curve on Celo. Includes contract addresses, interaction patterns, and yield strategies.

### MiniPay App Builder
Build Mini Apps for MiniPay (20M+ wallet activations). Wallet detection, auto-connect patterns, stablecoin payments, phone number resolution, testing with ngrok, and ready-to-use code templates. Includes the official submission checklist (UI copy rules, 360×640, PageSpeed, ToS/Privacy, 24h SLA).

### AI Agent Builder
ERC-8004 (Agent Trust Protocol), Self Agent ID (proof-of-human), the Celo Agent Visa program, x402 (HTTP micropayments, with Celo's hosted facilitator at [x402.celo.org](https://x402.celo.org)), Celo MCP Server, and the Agent Skills specification. Build onchain agents that transact autonomously on Celo.

### Chain Migration
Move or expand an existing EVM app onto Celo from another L2 (Lisk, Base, Optimism, Mode, Ink, Unichain, Soneium, Zora, Fraxtal). Audits the repo for chain IDs, RPC hosts, and hardcoded token addresses, then maps tokens and protocols and applies the edits. Covers the two changes that silently break working code: the gas token (ETH → CELO, plus CIP-64 fee abstraction) and CELO token duality — where ported `WETH.deposit()` reverts, `receive()` never fires on the ERC-20 path, and a CELO approval exposes the user's gas balance.

### Security & Audit Readiness
Celo-specific security patterns (CELO duality, CIP-64 fee abstraction, Aave aToken drift, Mento circuit breakers, post-L2 epoch effects). Chain-agnostic Solidity audits defer to [pashov/skills](https://github.com/pashov/skills).

### Governance
On-chain governance reference: proposal lifecycle, voting with Mondo/CeloCLI, Security Council, epoch rewards, and carbon offset fund.

### Contract Addresses
150+ verified addresses from docs.celo.org — core protocol, 15+ Mento stablecoins, L1 bridge contracts, Uniswap V3/V4, Aave V3, Morpho Blue, and testnet deployments.

### Grant Matchmaking
20+ grant programs tracked (3 live, 17 past) with a matchmaking guide. Find the right grant based on what you're building.

### Builder Toolkit (Celopedia Growth skill)
Design, launch comms, go-to-market for Celo and MiniPay audiences, referral loops, analytics (PostHog, The Graph, RPC scaling), stablecoin business models, SEO, spec-driven development with AI coding agents, and the Celo brand kit. Lives in `skills/celopedia-growth-skill/` and is listed in the plugin directory as `celopedia-growth`.

## Usage

Once installed, the skill activates automatically. Just describe what you need:

- *"What lending protocols exist on Celo?"*
- *"Set up a Foundry project for Celo with fee abstraction"*
- *"Give me the Uniswap V4 contract addresses on Celo mainnet"*
- *"I want to build a payments Mini App — show me how"*
- *"How do I integrate Aave V3 on Celo?"*
- *"What grants can I apply to for a DeFi project?"*
- *"How saturated is the DEX vertical on EVM chains?"*
- *"Build an AI agent that makes micropayments with x402"*
- *"I'm building on Lisk — how do I move my app to Celo?"*
- *"Report a bug / request a feature"* — the skill routes it to the right Celo repo and files a GitHub issue (or a PR for small doc/reference fixes)

## Data Sources

| Source | What | Auth |
|--------|------|------|
| [The Grid](https://beta.node.thegrid.id/graphql) | 6,300+ crypto products, live ecosystem data | None (public) |
| [docs.celo.org](https://docs.celo.org) | Contract addresses, network info, documentation | None |
| [DefiLlama](https://defillama.com/chain/Celo) | TVL data (linked, not embedded) | None |
| [Carbon DeFi](https://docs.carbondefi.xyz) | Contract addresses, MCP server, strategy patterns | None |
| [celo-org/agent-skills](https://github.com/celo-org/agent-skills) | SDK patterns, code examples | None |

## Structure

Two skills live under `skills/`, each organized into topic-grouped references: `celopedia-skill/` (everything below except the Builder Toolkit and Brand tables) and `celopedia-growth-skill/` (those two tables). In each, `SKILL.md` is the main definition; everything else is loaded on demand.

Two plugin roots mirror them for the Claude plugin directory: `plugin/` holds `celopedia-skill`, `plugin-growth/` holds `celopedia-growth-skill`. Each holds a manifest, the icon, a listing README and a copy of its skill. Submit each folder as its own plugin (plugin path `plugin` or `plugin-growth`; validating the repo root instead reports a missing manifest and every script and test file as blockers). After editing a skill, refresh its mirror:

```bash
rsync -a --delete skills/celopedia-skill/ plugin/skills/celopedia-skill/
rsync -a --delete skills/celopedia-growth-skill/ plugin-growth/skills/celopedia-growth-skill/
```

CI (`plugin-mirror.yml`) checks that each mirror matches, that each `plugin.json` `version` equals its `SKILL.md` `version`, that each plugin's non-image text stays under the directory's 500 KiB cap, and that no text matches a pattern the directory validator refuses (launchers, `@latest`, credentials read from the environment, a plugin file named inside a code block).

### Ecosystem Intelligence

| File | What |
|------|------|
| [`network-info.md`](skills/celopedia-skill/references/network-info.md) | Chain IDs, RPCs, explorers, fee currencies, RPC limits |
| [`contracts.md`](skills/celopedia-skill/references/contracts.md) | 150+ verified contract addresses |
| [`ecosystem.md`](skills/celopedia-skill/references/ecosystem.md) | 30+ DeFi protocols, infra, MiniPay apps |
| [`the-grid-skill.md`](skills/celopedia-skill/references/the-grid-skill.md) | 9 GraphQL query templates for The Grid |
| [`grants-funding.md`](skills/celopedia-skill/references/grants-funding.md) | Grant programs with mandatory live-fetch directive |
| [`docs-map.md`](skills/celopedia-skill/references/docs-map.md) | Full `docs.celo.org` sitemap (~150 pages) |
| [`live-data-sources.md`](skills/celopedia-skill/references/live-data-sources.md) | DefiLlama, The Grid, RPC, Celoscan, Blockscout, Mondo, Forum and growthepie APIs |

### Builder Assistant

| File | What |
|------|------|
| [`builder-guide.md`](skills/celopedia-skill/references/builder-guide.md) | Celo-specific dev patterns and gotchas |
| [`dev-templates.md`](skills/celopedia-skill/references/dev-templates.md) | Foundry, Hardhat, Viem, Wagmi configs |
| [`sdk-reference.md`](skills/celopedia-skill/references/sdk-reference.md) | SDK quick reference and selection guide |
| [`migrating-from-another-chain.md`](skills/celopedia-skill/references/migrating-from-another-chain.md) | Move a dApp to Celo from another L2: repo audit, token/protocol mapping, gas token + duality breaks |

### DeFi

| File | What |
|------|------|
| [`defi-protocols.md`](skills/celopedia-skill/references/defi-protocols.md) | Deep protocol reference (Uniswap, Aave, Carbon DeFi, Morpho, Mento) with live APY fetching |
| [`stablecoin-orchestration.md`](skills/celopedia-skill/references/stablecoin-orchestration.md) | Fiat ↔ stablecoin rails via Bridge (Stripe): virtual accounts, payouts, cards, issuance |
| [`bulk-payouts.md`](skills/celopedia-skill/references/bulk-payouts.md) | Mass payouts on-chain: verified batch contracts, measured gas and batch sizing, anti-sybil |

### MiniPay App Builder

| File | What |
|------|------|
| [`minipay-guide.md`](skills/celopedia-skill/references/minipay-guide.md) | Complete MiniPay development guide |
| [`minipay-templates.md`](skills/celopedia-skill/references/minipay-templates.md) | Ready-to-use Mini App code templates |
| [`minipay-scaffold-from-scratch.md`](skills/celopedia-skill/references/minipay-scaffold-from-scratch.md) | Raw Next.js + viem setup (alternative to Celo Composer) |
| [`minipay-app-fit.md`](skills/celopedia-skill/references/minipay-app-fit.md) | Should you target MiniPay? Product-channel fit scorecard and category opportunity map |
| [`odis-socialconnect.md`](skills/celopedia-skill/references/odis-socialconnect.md) | ODIS (PnP), OdisPayments, FederatedAttestations |
| [`minipay-live-apps.md`](skills/celopedia-skill/references/minipay-live-apps.md) | Discovery snapshot: live Mini Apps, categories, country targeting |
| [`minipay-requirements.md`](skills/celopedia-skill/references/minipay-requirements.md) | Two-stage MiniPay listing flow: Stage 1 intake form (`minipay.to/mini-apps`) and Stage 2 post-call readiness checklist |
| [`minipay-common-mistakes.md`](skills/celopedia-skill/references/minipay-common-mistakes.md) | Symptom → cause → fix router for rejected or misbehaving Mini Apps |
| [`minipay-performance.md`](skills/celopedia-skill/references/minipay-performance.md) | Measure and optimize Mini App load speed against the listing requirement |
| [`minipay-docs-map.md`](skills/celopedia-skill/references/minipay-docs-map.md) | Page-by-page index of `docs.minipay.xyz` (getting started, guides, technical references, deeplinks) |

### Builder Toolkit (`skills/celopedia-growth-skill/`)

Non-protocol problems — the things that stall a project after the code works.

| File | What |
|------|------|
| [`growth-diagnostic.md`](skills/celopedia-growth-skill/references/growth-diagnostic.md) | Entry point: "where are you stuck?" — routes to the right toolkit file |
| [`growth-gtm.md`](skills/celopedia-growth-skill/references/growth-gtm.md) | Go-to-market for Celo and MiniPay audiences: ICP, channels, launch sequencing |
| [`growth-comms.md`](skills/celopedia-growth-skill/references/growth-comms.md) | Narrative, build-in-public cadence, launch-grade content |
| [`growth-ux-design.md`](skills/celopedia-growth-skill/references/growth-ux-design.md) | UX and design differentiation; MiniPay copy rules |
| [`growth-referrals.md`](skills/celopedia-growth-skill/references/growth-referrals.md) | Referral loops, dual-sided incentives, anti-sybil |
| [`growth-analytics.md`](skills/celopedia-growth-skill/references/growth-analytics.md) | On-chain and off-chain measurement: RPC, The Graph, PostHog |
| [`growth-seo.md`](skills/celopedia-growth-skill/references/growth-seo.md) | SEO playbook with country-specific worked examples |
| [`business-model.md`](skills/celopedia-growth-skill/references/business-model.md) | Designing a revenue layer: commissions, subscriptions, capturing stablecoin flow |
| [`dev-methodology.md`](skills/celopedia-growth-skill/references/dev-methodology.md) | Spec-driven development: working with AI coding agents on Celo projects |

### Brand & Attribution

| File | What |
|------|------|
| [`brandkit.md`](skills/celopedia-growth-skill/references/brandkit.md) | Official Celo brand kit: logo usage, naming, what needs permission (growth skill) |
| [`attribution-tags.md`](skills/celopedia-skill/references/attribution-tags.md) | Attribution tags (ERC-8021) — tag transactions for impact tracking & future rewards |

### Platform Features

| File | What |
|------|------|
| [`governance.md`](skills/celopedia-skill/references/governance.md) | On-chain governance reference |
| [`ai-agents.md`](skills/celopedia-skill/references/ai-agents.md) | ERC-8004, x402 + hosted Celo facilitator, MCP, Agent Skills |
| [`self-agent-id.md`](skills/celopedia-skill/references/self-agent-id.md) | Self Agent ID: proof-of-human on ERC-8004, soulbound NFT on Celo |
| [`agent-vault.md`](skills/celopedia-skill/references/agent-vault.md) | Agent Vault (Self Labs): card payments and logins for agents with spending limits — not a Celo protocol |
| [`security-patterns.md`](skills/celopedia-skill/references/security-patterns.md) | Celo-specific security risks (pairs with [pashov/skills](https://github.com/pashov/skills)) |
| [`feedback.md`](skills/celopedia-skill/references/feedback.md) | Route bug reports / feature requests to the right Celo repo and file via `gh` |

## Contributing

Data is sourced from official Celo documentation. If you find outdated information:

1. Check [docs.celo.org](https://docs.celo.org) for the current value
2. Update the relevant reference file
3. Bump the version in that skill's `SKILL.md` and in its plugin manifest (`plugin/` or `plugin-growth/`), then refresh the mirror
4. Open a PR

## License

[Apache-2.0](LICENSE)
