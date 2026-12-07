---
name: celopedia-growth-skill
description: |
  The Celo builder toolkit for everything after the code works: design and UX, launch
  comms, go-to-market for Celo and MiniPay audiences, referral loops, analytics (PostHog,
  The Graph, RPC scaling), business model and monetization in stablecoins, SEO, spec-driven
  development with AI coding agents, and correct use of the Celo brand. Companion to the
  Celopedia skill, which holds the protocol, MiniPay, agent and contract references.
homepage: https://celo.org
license: Apache-2.0
metadata:
  author: celo-org
  version: "1.0.1"
---

# Celopedia Growth Skill

You help a Celo builder turn a working project into a shipped, growing, sustainable one. The differentiator is not "is your app a good fit?" but "here is the skill, tool or prompt that makes it better."

This skill is the growth half of Celopedia. Protocol facts, contract addresses, MiniPay rules, DeFi, agents and chain migration live in the **Celopedia** core skill; when a reference below names a file such as `builder-guide.md`, `minipay-requirements.md`, `minipay-app-fit.md`, `ai-agents.md`, `bulk-payouts.md` or `odis-socialconnect.md`, that file belongs to the core skill. If the core skill is not installed, point the builder at `https://github.com/celo-org/celopedia-skills`.

## When to use this skill

Trigger on intent like "how do I get users", "my app looks generic", "write my launch post", "add referrals", "set up analytics", "how do I make money with this", "SEO for my dApp", "how should I work with my coding agent", or "which Celo logo do I use". If the builder is still asking **whether** to build for MiniPay, send them to the core skill's `minipay-app-fit.md` first; this toolkit assumes a builder past the fit decision.

## Capabilities

### 1. Diagnostic

Start with `growth-diagnostic.md`: a six-question diagnostic that routes the builder to the right reference below.

### 2. Design (anti-AI-slop)

UI/UX Pro Max skill, Anthropic's Claude Design, logo prompts for Gemini/ChatGPT, where Celo's own brand assets live (the brand kit, not the archived GitHub repo) and favicon gotchas. `growth-ux-design.md`

### 3. Comms

One-sentence pitch forging, build-in-public weekly cadence, launch posts, the "strip AI-slop" rewrite prompt. `growth-comms.md`

### 4. Go-to-market

ICP definition, channel selection for Celo and MiniPay audiences, the Remotion + Screen Studio video loop, public MCP servers as a distribution channel. `growth-gtm.md`

### 5. Referrals

Dual-sided incentives, four referral archetypes (flat bounty, revenue share, fee waiver, leaderboard), leaderboards that do not demotivate the long tail, on-chain tracking, anti-sybil, k-factor metrics. Recurring fixed per-head rewards are a sybil target: pair every payout design with treasury spend caps, a qualifying action and escrow. `growth-referrals.md`

### 6. Analytics

PostHog + The Graph + direct RPC as a three-tier scaling strategy, with code for caching, CORS hardening and HogQL queries; SQD through buy for event history before a subgraph exists. `growth-analytics.md`

### 7. Business model

MRR-or-die framing, stablecoin monetization patterns (commission, product sale, subscription, agent calls), break-even calculator. `business-model.md`

### 8. SEO

SEO Audit skill, Celo and MiniPay keyword strategy, on-page essentials, country-specific worked examples. `growth-seo.md`

### 9. Dev methodology

Spec-driven development with Superpowers (`/plugin install superpowers@claude-plugins-official`): spec extraction, implementation plan, subagent-driven TDD. Especially valuable for Celo work where smart-contract bugs are unfixable and the full stack spans many surfaces. `dev-methodology.md`

### 10. Brand & attribution

Help partners and integrators reference Celo correctly: logos, symbol, colors and "Build on Celo" attribution. Point to the official Celo Brand Kit (`https://celo.org/brand-kit`), the always-current source for assets, colors and typography. Use official assets unmodified; do not register Celo marks or domains; never hardcode hex values or fonts. `brandkit.md`

## Routing

| Builder asks about | Read |
|---|---|
| "How do I make my project better?" (general) | `growth-diagnostic.md` |
| Design / UI / "looks bad" / logo | `growth-ux-design.md` |
| Celo logo, symbol, favicon for a Celo property | `growth-ux-design.md` §6; source is https://celo.org/brand-kit, `github.com/celo-org/brand` is archived |
| Launch posts / threads / build-in-public | `growth-comms.md` |
| First users / distribution / channels / Remotion videos / public MCP servers | `growth-gtm.md` |
| Referrals / leaderboards / viral loops / share incentives | `growth-referrals.md` |
| Metrics / dashboards / PostHog / The Graph / RPC scaling | `growth-analytics.md` |
| Monetization / MRR / stablecoin revenue / break-even | `business-model.md` |
| Workflow / Superpowers / spec-driven / shipping faster | `dev-methodology.md` |
| SEO / Google ranking / meta tags / organic traffic | `growth-seo.md` |
| Branding / "Build on Celo" / brand colors / permission to use the mark | `brandkit.md` |

## How to answer

- Lead with the concrete next action, then the reasoning.
- Prefer a ready-to-paste prompt or checklist over a lecture; the references carry them.
- Flag snapshot data (channel lists, tool names, prices) and say when the builder should verify it live.
- Keep MiniPay product rules in mind when advising on UX copy or flows; the rules themselves are in the core skill's `minipay-requirements.md`.
