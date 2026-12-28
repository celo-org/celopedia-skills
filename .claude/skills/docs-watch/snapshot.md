# docs-watch snapshot — facts we depend on

Baseline seeded: 2026-07-07 (from the repo's own reference files, not a fresh
live fetch — their own "Last updated" stamp is 2026-04-15, so treat this
snapshot as unverified against live sources until the first real run).

Last attempt: 2026-12-28 — PARTIAL BLOCK, same pattern as every run since
2026-08-24 (same `403`/connection-refused signature, confirmed with a retry, for every host
below, including a second direct check of `www.celopg.eco`: it connects fine and 301-redirects
to the bare `celopg.eco`, which is itself still blocked — same redirect-target pattern as every
prior run, not new): `celopg.eco`, `docs.minipay.xyz`, `minipay.to`, `developer.minipay.to`,
`link.minipay.xyz`, `askbots.ai`, `api.x402.celo.org`/`x402.celo.org`, `ramp.ripio.com`,
`bridge.ripio.com`, `api.textilecredit.com`, `api.geckoterminal.com`, `li.quest` — an eleventh
consecutive run blocked on `celopg.eco`/`docs.minipay.xyz` specifically. Reachable:
`docs.celo.org`, `api.llama.fi`, `forno.celo.org`. **New this run: source 8 (the celo-org/docs
monthly freshness run) could not be checked at all** — `gh api repos/celo-org/docs/...` returns
"GitHub access to this repository is not enabled for this session" (this session's GitHub scope
is `celo-org/celopedia-skills` only); a `search/issues` query scoped to `repo:celo-org/docs` ran
but returned zero hits for a "Docs freshness" PR or issue title, which is not conclusive given
the direct-access denial. Flagged in this run's PR as a tooling gap, not re-attempted via
`add_repo` (out of this session's repository scope). **Findings this run:**
1. **2 new docs.celo.org pages, 2 pages gone as standalone URLs** (reference update): diffed the
   full live `llms.txt` URL list (232 URLs) against every URL in `docs-map.md`. New: "Kulfi
   Hardfork" (`operate/notices/kulfi-upgrade`) and "Kulfi Upgrade" (`operate/specification/upgrades/kulfi`)
   — the notice and technical-spec pages for an upcoming OP Stack maintenance hardfork that moves
   CELO, Celo's gas token, from the legacy custom-gas-token design to Custom Gas Token v2: a new
   dedicated `CeloGasBridgeL1` (Ethereum) / `CeloGasBridgeL2` (Celo) pair takes over native CELO
   bridging from `OptimismPortal2`, which currently holds the L1 CELO. Both pages confirmed live
   (200), added to `docs-map.md`'s Operate — Notices & Hardforks and Operate — L2 Specification
   sections respectively. **Not a contracts.md/network-info.md edit this run** — see Needs Review
   below. **Correction (2026-12-28 review, ghozzza):** the first push of this branch said the
   new bridge's addresses "aren't published yet" without qualification — wrong. `CeloGasBridgeL2`
   is a Celo predeploy, already published at `0x42000000000000000000000000000000000007ef` (spec
   page §L2 changes); only `CeloGasBridgeL1`'s Ethereum-side address is still TBD (spec page
   §CeloGasBridgeL1: "Its addresses are TBD"). Tentative mainnet dates 2027-01-14 cutoff /
   2027-01-25 upgrade, still "tentative" per the page itself. `contracts.md` still correctly
   reflects the *current*, pre-Kulfi bridge (`OptimismPortalProxy` as the L1 CELO custodian) —
   not editing it for the L1 side's TBD address, and not adding the L2 predeploy address either,
   since it's one half of a bridge pair that doesn't exist yet operationally. Added a short
   Kulfi warning to `network-info.md` next to the Native Bridge line per the same review's
   non-blocking suggestion. Gone as standalone pages: "Vibe Coding"
   (`build/agents/vibe-coding`, 308→`build/agents/use-docs-with-ai`) and "Supra"
   (`build/tools/oracles/supra`, 308→`build/tools/oracles/index`, the Oracles Overview index,
   which now carries its own note confirming Supra doesn't serve Celo — independently checked
   on that live page, not just taken from celo-org/docs#2485 per the review) — removed because
   Supra stopped serving Celo, not a reorganization. Both dropped from `docs-map.md` with a
   note, and also dropped from `ecosystem.md`'s own
   Oracles table and AI & Agent Infrastructure list, which still linked both (missed on the
   first push; `docs-map.md` isn't the only file that mirrors the sitemap). No
   other sitemap additions, removals, or renames beyond the already-out-of-scope Celo CLI 19
   per-subcommand pages. `api-reference/openapi.json` still 404.
2. `contracts.md` re-verified address-by-address against live `core-contracts`,
   `stablecoin-contracts`, `l1-contracts`, `uniswap-contracts` — unchanged from 2026-12-07. The
   `stablecoin-contracts` live page now visibly includes every third-party token (previously
   this file's own note said those were sourced from `build-with-local-stablecoin` instead) with
   both mainnet and Celo Sepolia columns — a presentation change on docs.celo.org's side, not a
   fact change: every address checked (including USA₮'s feeCurrency-adapter-vs-token-address
   pair) still matches `contracts.md` exactly. `network-info.md`'s chain IDs, RPC, and all 7
   named fee-currency addresses (re-verified against the live `fee-currencies` page, which now
   also publishes a full Celo Sepolia fee-currency table — not previously tracked, not flagged,
   same "testnet subset out of scope" gap as the Sepolia core-contract rows noted on 2026-12-07)
   unchanged.
3. `ecosystem.md`'s tracked DefiLlama Celo-chain TVL figures: all but two moved by well under 2×
   versus last-recorded values (Textile FX $807K → $871K, Uniswap V3 $3.20M → $3.19M, Aave V3
   $2.55M → $2.26M, Mento V2 $903K → $902K, stCELO $786K → $791K, Ubeswap V2 $798K → $630K,
   Uniswap V4 $739K → $764K, Feather $463K → $461K, Morpho Blue $464K → $465K, Mento V3 $529K →
   $490K, Curve DEX $273K → $152K, TheDeep $241K → $233K, ICHI $221K → $213K, Untangled Vault
   $144K → $144K) — per this file's own >2×/zero-cross rule, no figures updated. AutoRange
   ($35.0K) and Velodrome V3 ($30.4K) stay below/at the floor. **Needs review — two zero-crosses:**
   Superfluid ($427K → **$0**) and SushiSwap ($186K → **$0**) both now show exactly `chainTvls.Celo
   = 0` on DefiLlama (key present, not missing — `Celo` still listed in both protocols'
   `chains` array, neither flagged `deadUrl`). Given this exact kind of signal has been a
   DefiLlama data-quality false positive before (Toucan's `deadUrl`/`chains: []` flags, the
   2026-10-16 `.tvl`-vs-`chainTvls.Celo` methodology bug), this is left unresolved for a human
   to decide — real liquidity drain vs. a DefiLlama attribution gap — rather than removed from
   `ecosystem.md`'s DEXes / Payments & Streaming tables on this run's own say-so.
4. **Unresolved from last run, unchanged — not re-flagged as new:** Toucan Protocol still shows
   `chains: []` and `deadUrl: true` on DefiLlama, still pending a human check from an
   unrestricted network. LayerZero V2 (Celo TVL now ~$488K, still Bridge category with no
   fitting DeFi-Protocols-table row, still pending a human categorization call), Autofarm (still
   `deadUrl: true` on DefiLlama, ~$10.5K, unchanged), and Moola Market (~$674K, exclusion
   decision stands).
5. Source 7's on-chain checks (`forno.celo.org`) ran clean: Aave `getReservesList` still decodes
   to USDC/USDT/EURm/USDm/CELO/WETH (no wFIAT), CapyFi Comptroller `eth_getCode` still returns
   `0x` (no code) — both unchanged from 2026-12-07. Every third-party wFIAT/x402 API is still
   blocked (see above); liquidity/route/x402-asset facts in section 7 remain unverified, still
   dated 2026-10-22.
`SKILL.md` bumped 2.17.8 → 2.17.9 for this data refresh; `plugin/` mirror
(`plugin/skills/celopedia-skill/`, `plugin/.claude-plugin/plugin.json`) synced to match. See PR
for this run, `docs-watch/2026-12-28` branch.

Last attempt: 2026-12-07 — PARTIAL BLOCK, same pattern as every run since
2026-08-24 (403 "no rule or network setting allows this host" on the CONNECT tunnel, confirmed
with a retry, for every host below): `celopg.eco` (both `www.celopg.eco`'s redirect target and
the bare domain), `docs.minipay.xyz`, `minipay.to`, `developer.minipay.to`, `link.minipay.xyz`,
`askbots.ai`, `api.x402.celo.org`/`x402.celo.org`, `ramp.ripio.com`, `bridge.ripio.com`,
`api.textilecredit.com`, `api.geckoterminal.com`, `li.quest` — a tenth consecutive run blocked on
`celopg.eco`/`docs.minipay.xyz` specifically. Reachable: `docs.celo.org`, `api.llama.fi`,
`forno.celo.org`. **Findings this run:**
1. **2 new docs.celo.org pages, 2 pages gone as standalone URLs** (reference update): diffed the
   full live `llms.txt` URL list (231 URLs) against every URL in `docs-map.md`. New: "Agentic
   DeFi on Celo" (`build/agents/defi` — an agent quotes/settles FX between local stablecoins on
   Textile, swaps on Uniswap, and lends on Aave or Morpho on Celo, paying gas in whichever
   stablecoin it holds) and "Altana: Agent Wallets with Onchain Limits" (`build/agents/altana` —
   a self-custodial agent wallet with a session key whose spend cap, contract allowlist, and
   expiry are enforced onchain), both added to `docs-map.md`'s Build — Agents section, both
   confirmed live (200). Gone: "Build with Farcaster" (`build/build-with-farcaster`) and
   "Introduction to SocialConnect" (`build/build-on-socialconnect`) no longer appear in
   `llms.txt` as standalone pages — both now 308-redirect into an anchor on a different existing
   page (`build/quickstart#farcaster-miniapp` and `build/build-with-self#self-connect`
   respectively, confirmed with curl), so content likely folded inline rather than removed
   outright. Both rows dropped from `docs-map.md`'s Build section with a note. No other sitemap
   additions, removals, or renames beyond the already-out-of-scope Celo CLI 19 per-subcommand
   pages. `api-reference/openapi.json` still 404.
2. `contracts.md` re-verified address-by-address against live `core-contracts`,
   `stablecoin-contracts`, `l1-contracts`, `uniswap-contracts` — unchanged from 2026-11-23.
   `network-info.md`'s chain IDs, RPC, and all 20 fee-currency addresses (re-verified against the
   live `fee-currencies` page) unchanged.
3. `ecosystem.md`'s tracked DefiLlama Celo-chain TVL figures all moved by well under 2× versus
   last-recorded values (e.g. Textile FX $936K → $807K, Uniswap V3 $3.16M → $3.20M, Aave V3
   $2.67M → $2.55M, Mento V2 $999K → $903K, stCELO $872K → $786K, Ubeswap V2 $878K → $798K,
   Uniswap V4 $731K → $739K, Feather $487K → $463K, Morpho Blue $475K → $464K, Mento V3 $514K →
   $529K, Superfluid $461K → $427K, Curve DEX $273K → $273K, TheDeep $243K → $241K, ICHI $222K →
   $221K, SushiSwap $197K → $186K, Untangled Vault $144K → $144K) — per this file's own
   >2×/zero-cross rule, no figures updated. AutoRange ($35.5K) and Velodrome V3 ($30.3K) stay
   below/at the floor.
4. **Unresolved from last run, unchanged — not re-flagged as new:** Toucan Protocol still shows
   `chains: []` and `deadUrl: true` on DefiLlama (no change from 2026-11-23's new-this-run flag);
   `toucan.earth` still blocked outright by this sandbox's egress proxy, so still pending a human
   check from an unrestricted network. LayerZero V2 (Celo TVL now ~$549K, still Bridge category
   with no fitting DeFi-Protocols-table row, still pending a human categorization call), Autofarm
   (still `deadUrl: true` on DefiLlama, ~$10.5K, `autofarm.network` still blocked outright by this
   sandbox so reachability still can't be checked here), and Moola Market (~$736K,
   `mm.moola.market` still unreachable from this sandbox; exclusion decision stands).
5. Source 7's on-chain checks (`forno.celo.org`) ran clean: Aave `getReservesList` still decodes
   to USDC/USDT/EURm/USDm/CELO/WETH (no wFIAT), CapyFi Comptroller `eth_getCode` still returns
   `0x` (no code) — both unchanged from 2026-11-23. Every third-party wFIAT/x402 API is still
   blocked (see above); liquidity/route/x402-asset facts in section 7 remain unverified, still
   dated 2026-10-22.
`SKILL.md` bumped 2.16.5 → 2.16.8 for this data refresh (2.16.6 and 2.16.7 go to PRs earlier in the merge order) (it had moved to 2.16.5 via unrelated
feature PRs since the last docs-watch run); `plugin/` mirror (`plugin/skills/celopedia-skill/`,
`plugin/.claude-plugin/plugin.json`) synced to match, since this run's edits touched
`skills/celopedia-skill/`. See PR for this run, `docs-watch/2026-12-07` branch.

Last attempt: 2026-11-23 — PARTIAL BLOCK, same pattern as every run since
2026-08-24 (403 connect_rejected on the CONNECT tunnel, confirmed with a
retry, for every host below): `celopg.eco` (both `www.celopg.eco`'s redirect
target and the bare domain), `docs.minipay.xyz`, `minipay.to`,
`developer.minipay.to`, `link.minipay.xyz`, `askbots.ai`,
`api.x402.celo.org`/`x402.celo.org`, `ramp.ripio.com`, `bridge.ripio.com`,
`api.textilecredit.com`, `api.geckoterminal.com`, `li.quest` — a ninth
consecutive run blocked on `celopg.eco`/`docs.minipay.xyz` specifically.
Reachable: `docs.celo.org`, `api.llama.fi`, `forno.celo.org`. **Findings this
run:**
1. **2 new docs.celo.org pages** (reference update): "buy: Pay for APIs from
   an agent" (`build/agents/buy` — an x402 payment CLI/client that lets an
   agent or CLI pay for HTTP APIs, data, and compute in stablecoins on Celo)
   added to `docs-map.md`'s Build — Agents section, and "Pinax"
   (`build/tools/indexers/pinax` — Firehose/Substreams block streaming and
   JSON-RPC archive-state queries) added to Build — Tools: Infrastructure
   (Indexers). Both confirmed live (200). No other sitemap additions,
   removals, or renames beyond the already-out-of-scope Celo CLI 19
   per-subcommand pages.
2. `contracts.md` re-verified address-by-address against live
   `core-contracts`, `stablecoin-contracts`, `l1-contracts`,
   `uniswap-contracts` — unchanged from 2026-11-16. `network-info.md`'s
   chain IDs, RPC, and all 20 fee-currency addresses (re-verified against the
   live `fee-currencies` page) unchanged.
3. `ecosystem.md`'s tracked DefiLlama Celo-chain TVL figures all moved by
   well under 2× versus last-recorded values (e.g. Textile FX $1.31M →
   $936K [1.4×], Aave V3 $2.45M → $2.67M, Mento V2 $1.07M → $999K, Ubeswap V2
   $727K → $878K, stCELO $932K → $872K, Uniswap V4 $764K → $731K) — per this
   file's own >2×/zero-cross rule, no figures updated.
4. **Needs review — Toucan Protocol has dropped off DefiLlama's Celo chain
   list entirely.** Previously tracked in `ecosystem.md`'s RWA table with
   Celo TVL ~$156K-159K and a `deadUrl: true` flag that a 2026-10-28 human
   reviewer found to be a false positive (toucan.earth was confirmed live
   from an unrestricted network). This run, `api.llama.fi/protocols` shows
   Toucan Protocol with **`chains: []`** (no chains at all, not just no
   Celo) and no `url` — a more severe signal than the earlier false-positive
   deadUrl flag, and `toucan.earth` is still blocked outright by this
   sandbox's egress proxy (403 connect_rejected, confirmed with a retry), so
   reachability can't be independently re-confirmed here. Given this exact
   protocol's prior false-positive history, this could be either a real
   DefiLlama delisting or another data-quality artifact — left in
   `ecosystem.md` unchanged pending a human check from an unrestricted
   network.
5. **Unresolved from last run, unchanged — not re-flagged as new:**
   LayerZero V2 (Celo TVL now ~$576K, still Bridge category with no fitting
   DeFi-Protocols-table row, still pending a human categorization call),
   Autofarm (still `deadUrl: true` on DefiLlama, ~$11.1K, `autofarm.network`
   still blocked outright by this sandbox so reachability still can't be
   checked here), and Moola Market (~$955K, `mm.moola.market` still
   unreachable from this sandbox; `moola.market` itself was confirmed live
   by the 2026-10-16 human reviewer but the exclusion decision stands).
6. Source 7's on-chain checks (`forno.celo.org`) ran clean: Aave
   `getReservesList` still decodes to USDC/USDT/EURm/USDm/CELO/WETH (no
   wFIAT), CapyFi Comptroller `eth_getCode` still returns `0x` (no code) —
   both unchanged from 2026-11-16. Every third-party wFIAT/x402 API is still
   blocked (see above); liquidity/route/x402-asset facts in section 7 remain
   unverified, still dated 2026-10-22.
`SKILL.md` bumped 2.16.3 → 2.16.4 for this data refresh. See PR for this
run, `docs-watch/2026-11-23` branch.

Last attempt: 2026-11-16 — PARTIAL BLOCK, same pattern as every run since
2026-08-24 (403 connect_rejected on the CONNECT tunnel, confirmed with a
retry, for every host below): `celopg.eco` (both `www.celopg.eco`'s redirect
target and the bare domain), `docs.minipay.xyz`, `minipay.to`,
`developer.minipay.to`, `link.minipay.xyz`, `askbots.ai`,
`api.x402.celo.org`/`x402.celo.org`, `ramp.ripio.com`, `bridge.ripio.com`,
`api.textilecredit.com`, `api.geckoterminal.com`, `li.quest` — an eighth
consecutive run blocked on `celopg.eco`/`docs.minipay.xyz` specifically.
Reachable: `docs.celo.org`, `api.llama.fi`, `forno.celo.org`. **Findings this
run:**
1. **1 new docs.celo.org page** (reference update): "x402: Add Celo to your
   endpoint" (`build/agents/x402-add-celo`) — added to `docs-map.md`'s
   Build — Agents section. No other sitemap additions/removals/renames
   beyond the already-out-of-scope Celo CLI 19 per-subcommand pages.
2. `contracts.md` re-verified address-by-address against live
   `core-contracts`, `stablecoin-contracts`, `l1-contracts`,
   `uniswap-contracts` — unchanged from 2026-11-02. `network-info.md`'s
   chain IDs, RPC, and all 20 fee-currency addresses unchanged.
3. `ecosystem.md`'s tracked DefiLlama Celo-chain TVL figures all moved by
   well under 2× versus last-recorded values (e.g. Textile FX $1.31M →
   $985K, Aave V3 $2.39M → $2.45M, Mento V2 $1.33M → $1.07M) — per this
   file's own >2×/zero-cross rule, no figures updated.
4. **Needs review — LayerZero V2 now clears the Celo TVL floor.**
   DefiLlama lists `layerzero-v2` with **~$549K** Celo TVL (`chainTvls.Celo`),
   category "Bridge", `deadUrl: null`, live at https://layerzero.network/ —
   not previously tracked as a DeFi-Protocols-table TVL entry (the existing
   `ecosystem.md` → Infrastructure → Bridges row for "LayerZero" is an
   informational docs link, not a TVL-tracked entry, and the DeFi Protocols
   table has no "Bridges" category among its existing ones: DEXes, Lending,
   Yield, Stablecoins, Liquid Staking, Derivatives, RWA,
   Payments/Streaming, Governance, Other). Whether/how to add it — new
   category vs. folding into an existing one — is a structural call left
   for a human; not auto-added.
5. **Needs review — Autofarm (`autofarm`, already tracked in
   `ecosystem.md`'s Yield & Liquidity Management table) now shows
   `deadUrl: true` on DefiLlama** (Celo TVL ~$11.4K, below floor anyway).
   This sandbox's egress proxy blocks `autofarm.network` outright (403
   connect_rejected, confirmed with a retry), so site reachability can't be
   independently confirmed from here — same situation as the Moola
   Market/Mobius Money "needs a working site" calls on 2026-10-16. Left in
   `ecosystem.md` unchanged pending a human check from an unrestricted
   network.
6. **Resolved, no action:** Uniswap V4's DefiLlama `chains` list now
   **includes** Celo (previously omitted, per the 2026-11-02 note) —
   DefiLlama is now attributing its ~$764K Celo TVL correctly; closes that
   observation.
7. Source 7's on-chain checks (`forno.celo.org`) ran clean: Aave
   `getReservesList` still decodes to USDC/USDT/EURm/USDm/CELO/WETH (no
   wFIAT), CapyFi Comptroller `eth_getCode` still returns `0x` (no code) —
   both unchanged from 2026-10-26/2026-11-02. Every third-party wFIAT/x402
   API is still blocked (see above); liquidity/route/x402-asset facts in
   section 7 remain unverified, still dated 2026-10-22.
`SKILL.md` bumped 2.15.1 → 2.15.2 for this data refresh. See PR for this
run, `docs-watch/2026-11-16` branch.

Last attempt: 2026-11-02 — PARTIAL BLOCK, same pattern as 2026-10-26 (403
connect_rejected on the CONNECT tunnel, confirmed with a retry, for every
host below): `celopg.eco` (via both `www.celopg.eco`'s 301 redirect target
and the bare domain directly), `docs.minipay.xyz`, `minipay.to`,
`developer.minipay.to`, `link.minipay.xyz`, `askbots.ai`/`www.askbots.ai`,
`api.x402.celo.org`/`x402.celo.org`, `ramp.ripio.com`, `bridge.ripio.com`,
`api.textilecredit.com`, `api.geckoterminal.com`, `li.quest`,
`moola.market`/`mm.moola.market`, `toucan.earth`, `mobius.money` — a sixth
consecutive run blocked on `celopg.eco`/`docs.minipay.xyz` specifically.
Reachable: `docs.celo.org`, `api.llama.fi`, `forno.celo.org` — sources 1-4
fully checked, and source 7's on-chain checks (Aave `getReservesList`,
CapyFi `eth_getCode`) ran fine and are unchanged from 2026-10-26. **One
real finding this run:** a new docs.celo.org page, "Sponsor Gas with
Pimlico on Celo" (`build/tools/wallets/pimlico`), added to `docs-map.md`'s
Wallets section. No other drift in sources 1-4: contracts.md's full
mainnet/Sepolia address set (core, L1, Uniswap V3/V4, Mento + external
stablecoins) re-verified unchanged; network-info.md's chain IDs, RPC, and
all 20 fee-currency addresses (7 named + 13 more Mento) unchanged;
ecosystem.md's tracked DefiLlama TVL figures all moved by well under 2×
(e.g. Textile FX $1.35M → $1.31M, Aave V3 $3.01M → $2.39M) — per this
file's own "only re-flag a >2× move" rule, no figures updated. Moola
Market ($1.08M, DefiLlama Celo Lending) and Mobius Money ($343K, still
`deadUrl: true`) remain excluded, unchanged from the 2026-10-16 decision —
not re-flagged as new needs-review, nothing new to decide. `SKILL.md`
bumped 2.15.0 → 2.15.1 (it had moved to 2.15.0 via unrelated feature PRs
since the last docs-watch run). See PR for this run,
`docs-watch/2026-11-02` branch.

Last attempt: 2026-10-26 — PARTIAL BLOCK, wider than previous runs (403
connect_rejected on the CONNECT tunnel, confirmed persistent with a retry,
for every host below): `celopg.eco`, `docs.minipay.xyz` (same two blocked
on every run since 2026-08-24), plus — new this run — `minipay.to`,
`developer.minipay.to`, `link.minipay.xyz` (MiniPay's own submission/
deeplink hosts, previously reachable), `askbots.ai`/`www.askbots.ai`,
`api.x402.celo.org`/`x402.celo.org`, `ramp.ripio.com`, `bridge.ripio.com`,
`api.textilecredit.com`, `api.geckoterminal.com`, `li.quest`,
`moola.market`/`mm.moola.market`, `toucan.earth`, `mobius.money`.
Reachable: `docs.celo.org`, `api.llama.fi`, `forno.celo.org` — sources 1-4
were fully checked on these, and source 7's on-chain checks (Aave
`getReservesList`, CapyFi `eth_getCode` via `forno.celo.org`) ran fine, but
every third-party wFIAT API was blocked. **Worth flagging as an
environment/allowlist issue** — this run's allowlist was noticeably
narrower than the 2026-10-21/10-22 runs that reached all of those hosts
successfully. See PR for this run, `docs-watch/2026-10-26` branch.
**2026-10-28 review correction (ghozzza, on the first push of this
branch):** that first push was cut from `main` before #89 (the
2026-10-19 run below) merged, so it redid #89's `contribute-to-celo`
rename and stale-link fixes and re-bumped `SKILL.md` to a version #89 had
already taken — rebased onto `main` post-#89 and reduced to just this
run's actual new findings (the 9 new docs.celo.org pages, the Textile FX
refresh, and this blocked-sources list); `SKILL.md` now bumps
2.13.1 → 2.13.2. The reviewer also independently confirmed `toucan.earth`
returns 200 with a live site despite DefiLlama's `deadUrl: true` — see
section 4, Toucan is **not** flagged as needs-review below (that first
push's flag was a false positive, withdrawn).

Last attempt: 2026-10-19 — PARTIAL BLOCK (celopg.eco: gateway 403 to CONNECT
via curl, `getaddrinfo ENOTFOUND` via WebFetch — org egress policy denial,
not the site itself; docs.minipay.xyz: same 403 via curl, same ENOTFOUND
via WebFetch) — see PR for this run, `docs-watch/2026-10-19` branch.
Sources 1-4 (docs sitemap, contracts, network info, DefiLlama TVL) were
reachable and verified. Source 5 (grant programs) and source 6 (MiniPay
docs) were not reachable — their own reference files (`grants-funding.md`'s
Live/Past program table, and `minipay-docs-map.md` /
`minipay-requirements.md` / `minipay-common-mistakes.md` in full) were left
untouched. As in the 2026-10-16 correction round, one cross-link fix each
in `grants-funding.md` and (previously) `minipay-docs-map.md` used
source-1 sitemap data to repair a dead docs.celo.org link, not a
source-5/6 re-verification — that distinction matters because it means
neither file's own live-sourced content has been checked since, respectively,
2026-08-28 and 2026-09-10.

Previous run: 2026-10-05, corrected 2026-10-16 — see PR #81,
`docs-watch/2026-10-05` branch, for the full record of that run (a
docs.celo.org Home/Build restructuring caught a day late, a DefiLlama TVL
methodology bug found and fixed by human review, and the Moola
Market/Mobius Money "needs a working site" decisions below).

**2026-10-16 correction round:** a human review on PR #81 (ghozzza) found
two real bugs in the 2026-10-05 run and one process violation, all fixed
on the same branch:
1. The `ecosystem.md` additions used each protocol's **total cross-chain**
   DefiLlama TVL (the `/protocols` list's `.tvl` field) instead of its
   **Celo-specific** TVL (`.currentChainTvls.Celo` from
   `/protocol/<slug>`). Re-checked against `chainTvls.Celo`: UNCX Network
   V3 is **$0** on Celo (not ~$34M), vfat.io **~$14.8K** (not ~$39.7M),
   Prime Protocol **~$237** and DefiLlama-flagged `deadUrl` (not ~$353K),
   AutoRange **~$64K** (not ~$504K) — all four now below this run's own
   ~$100K floor and removed. Textile FX **~$860K** on Celo (not ~$1.8M,
   which was its 5-chain total) — kept, figure corrected.
2. Mobius Money has real Celo TVL (~$349K) but its domain
   (`mobius.money`) now redirects to an unrelated site and DefiLlama
   marks its URL dead — removed per the same "needs a working site" bar
   applied to Moola Market below.
3. The "Needs review — Moola Market" note had been written directly into
   `ecosystem.md` — SKILL.md step 5 puts needs-review items in the PR
   body only, never in the shipped reference file. Moved out of
   `ecosystem.md`; stays in the PR body. The reviewer independently
   confirmed from an unrestricted network that `moola.market` returns 200
   but `mm.moola.market` still doesn't connect — leaving Moola out is
   still the right call, just documented in the right place now.

The reviewer also caught that docs.celo.org restructured **again** on
2026-10-06 (the day after the original run) — see section 1 below — and
flagged `docs-map.md:135-140`, a duplicate empty "L2 Specification" stub
left over from an earlier edit pass that pointed at a heading that no
longer existed; deleted. `api-reference/openapi.json` returns 404
(pre-existing, confirmed, not blocking).

## 1. Docs sitemap (`docs-map.md`)

- Source: `docs.celo.org/llms.txt`
- Last verified: 2026-12-28 (originally 2026-10-05; re-verified 2026-10-16
  after a second live restructuring, 2026-10-19 after a third, and again
  on 2026-10-26, 2026-11-02, 2026-11-16, 2026-11-23, 2026-12-07 and 2026-12-28 for new pages)
- **2026-12-28 finding: 2 new pages, 2 pages gone as standalone URLs.** Diffed the full live
  `llms.txt` URL list (232 URLs) against every URL in the file. New: "Kulfi Hardfork"
  (`operate/notices/kulfi-upgrade`) and "Kulfi Upgrade" (`operate/specification/upgrades/kulfi`)
  — both confirmed live (200), added to the Operate — Notices & Hardforks and Operate — L2
  Specification sections. These describe an upcoming hardfork that replaces `OptimismPortal2`'s
  role in CELO bridging with a new `CeloGasBridgeL1`/`CeloGasBridgeL2` pair; tentative dates only
  (mainnet cutoff 2027-01-14, upgrade 2027-01-25). `CeloGasBridgeL2` (Celo predeploy) is already
  published at `0x42000000000000000000000000000000000007ef`; only `CeloGasBridgeL1`'s
  Ethereum-side address is still TBD — see `contracts.md` section below and this run's PR, Needs
  Review. Gone as standalone pages: "Vibe Coding" (`build/agents/vibe-coding`,
  308→`build/agents/use-docs-with-ai`) and "Supra" (`build/tools/oracles/supra`,
  308→`build/tools/oracles/index`, which now notes Supra doesn't serve Celo, confirmed live —
  removed because Supra stopped serving Celo, not a reorganization) — both dropped from
  `docs-map.md` and `ecosystem.md` with a note. No
  other additions, removals, or renames beyond the already-tracked-as-out-of-scope
  Celo CLI 19 per-subcommand pages. `api-reference/openapi.json` still 404.
- **2026-12-07 finding: 2 new pages, 2 pages gone as standalone URLs.** Diffed
  the full live `llms.txt` URL list (231 URLs) against every URL in the file.
  New: "Agentic DeFi on Celo" (`build/agents/defi`) and "Altana: Agent Wallets
  with Onchain Limits" (`build/agents/altana`) — both added to Build — Agents,
  both confirmed live (200). Gone as standalone pages: "Build with Farcaster"
  (`build/build-with-farcaster`) and "Introduction to SocialConnect"
  (`build/build-on-socialconnect`) — both now 308-redirect into an anchor on a
  different existing page (`build/quickstart#farcaster-miniapp` and
  `build/build-with-self#self-connect`), so this reads as content folded
  inline rather than removed outright; both rows dropped from the Build
  section with a note pointing at the pages that now cover them. No other
  additions, removals, or renames beyond the already-tracked-as-out-of-scope
  Celo CLI 19 per-subcommand pages. `api-reference/openapi.json` still 404.
- **2026-11-23 finding: 2 new pages.** Diffed the full live `llms.txt` URL
  list (231 URLs) against every URL in the file: "buy: Pay for APIs from an
  agent" (`build/agents/buy`) — added to `docs-map.md`'s Build — Agents
  section — and "Pinax" (`build/tools/indexers/pinax`) — added to Build —
  Tools: Infrastructure (Indexers). Both confirmed live (200). No other
  additions, removals, or renames beyond the already-tracked-as-out-of-scope
  Celo CLI 19 per-subcommand pages. `api-reference/openapi.json` still 404.
- **2026-11-16 finding: 1 new page.** Diffed the full live `llms.txt` URL
  list (229 URLs) against every URL in the file: one new page, "x402: Add
  Celo to your endpoint" (`build/agents/x402-add-celo`) — added to
  `docs-map.md`'s Build — Agents section, next to the existing "x402: Get
  your endpoint discovered" page. No other additions, removals, or renames
  beyond the already-tracked-as-out-of-scope Celo CLI 19 per-subcommand
  pages. `api-reference/openapi.json` still 404.
- **2026-11-02 finding: 1 new page.** Diffed the full live `llms.txt` URL
  list (229 URLs) against every URL in the file: one new page,
  "Sponsor Gas with Pimlico on Celo" (`build/tools/wallets/pimlico`,
  ERC-4337 gas sponsorship via permissionless.js + viem) — added to
  `docs-map.md`'s Build — Tools: Wallets section. No other additions,
  removals, or renames beyond the already-tracked-as-out-of-scope Celo
  CLI 19 per-subcommand pages (still not individually tracked, per the
  index-page note). `api-reference/openapi.json` still 404.
- **2026-10-26 finding: 9 new pages, not a restructuring.** Diffed the
  full live `llms.txt` URL list against every URL currently in the file —
  three under `build/agents/*` (`ai-resources`, `agent-wallet` "Give Your
  Agent a Wallet and Test Funds", `askbots` — docs.celo.org now has its
  own AskBots page; the askbots.ai-sourced content in `ai-agents.md` is
  unchanged) and six under `build/tools/libraries-sdks/contractkit/*`
  (`contracts-wrappers-registry`, `data-encryption-key`,
  `migrating-to-viem`, `migrating-to-contractkit-v2`,
  `migrating-to-contractkit-v1`, `notes-web3-with-contractkit` — these
  are the same 6 ContractKit subpages the 2026-10-19 run's note at
  `docs-map.md` lines ~202-208 said were covered only by an index-page
  note, not individual rows; now added as rows). All 9 added to
  `docs-map.md`. No other live-vs-file deltas this run beyond the Celo
  CLI's 19 per-subcommand pages, still out of scope per that same note.
- **2026-10-19 finding: `contribute-to-celo/*` → `contribute/*` rename.**
  Diffed the live `llms.txt` (224 pages) against the file's own URL list
  and found every `contribute-to-celo/*` page 308-redirects to the same
  slug under `contribute/*` (spot-checked `index` and `builders`, both
  200 at the new path) — a bare prefix rename, no page additions or
  removals within that section. All 15 Contributing-section URLs in
  `docs-map.md` updated; "Regional DAOs" and "Attestation Service Release
  Process" re-confirmed absent under the new prefix too (404). The other
  39 live-vs-file URL deltas this diff turned up were pre-existing, already
  out of this file's tracked scope, not new drift: the Celo CLI's 19
  per-subcommand pages and 6 ContractKit migration/notes subpages, both
  already covered only by the index-page note at `docs-map.md` lines
  ~202-208, not by individual rows.
- **2026-08-24–09-10 restructuring** (stable, unaffected by what follows):
  `infra-partners/*` → `operate/*` wholesale (node operators, notices,
  hardfork archive); the old `/specs/*` section folded into
  `operate/specification/*`; the ~40-page `/legacy/*` tree replaced by a
  single consolidated page (now at `learn/celo-l1`, see below); Cel2 FAQ
  moved to `operate/operators/faq`; "Migrating a Celo L1 Node (legacy)"
  removed from the sitemap.
- **2026-10-06 restructuring** (one day after the 2026-10-05 run — missed
  then, caught and fixed on 2026-10-16): `home/*` → `learn/*` wholesale;
  `build-on-celo/*` and `tooling/*` merged into a single `build/*` tree
  (AI/agent pages → `build/agents/*`; everything under old `tooling/*` →
  `build/tools/*`). Network Information and L2 Architecture moved from
  `build-on-celo/*` into `learn/network/*`, not into `build/*` with the
  rest of the old build-on-celo pages — easy to get wrong. The 5-page
  MiniPay subtree under `build-on-celo/build-on-minipay/*` collapsed to a
  single `build/mini-apps/overview` page; `minipay-docs-map.md`'s
  docs.celo.org cross-links were updated to match (its `docs.minipay.xyz`
  content itself is unverified this run — see section 6). "Thirdweb SDK"
  (`tooling/libraries-sdks/thirdweb-sdk/index`) was removed outright, not
  moved. "Regional DAOs" (`contribute-to-celo/daos`) and "Attestation
  Service Release Process"
  (`contribute-to-celo/release-process/attestation-service`) are also gone
  from the live sitemap.
- New pages (both restructurings combined): Celina, Self Agent ID, x402
  endpoint discovery, Build with USA₮, Introduction to SocialConnect,
  Metadata and Claims, a Staking subtree (index, locked-celo,
  validator-elections, validator-groups, voting,
  key-management/{summary,detailed,key-rotation}), a Wit Oracle page, and
  **Agent Vault** (`build/agents/agent-vault`, added 2026-10-15 — card
  payments and logins for agents via MCP/SDK/HTTP API using mock tokens).
- `docs-map.md` has been rewritten from scratch against the current
  `llms.txt` (patching an already-stale file compounds errors faster than
  it fixes them); see the PR diff for full page-by-page detail. Also fixed:
  a duplicate, empty "## L2 Specification" stub left at the old
  `docs-map.md:135-140` by an earlier edit pass, pointing at a heading
  ("Infrastructure → Operate") that didn't exist and duplicating the real
  "Operate — L2 Specification" section — deleted.
- `api-reference/openapi.json` returns 404 — confirmed, pre-existing,
  unrelated to either restructuring, not blocking.

## 2. Contract addresses (`contracts.md`)

- Source: `docs.celo.org/build/tools/contracts/*` (was `tooling/contracts/*`
  before the 2026-10-06 restructuring; `contracts.md`'s own "Source:" link
  and its third-party-stablecoin cross-link were still pointing at the old
  path until this run — fixed, using source-1 data, not new contract-data
  drift)
- Last verified: 2026-12-28 (previously 2026-12-07, 2026-11-23, 2026-11-16, 2026-11-02, 2026-10-26, 2026-10-19, 2026-10-05)
- **2026-12-28: re-verified, no drift.** Fetched `core-contracts`,
  `l1-contracts`, `uniswap-contracts`, `stablecoin-contracts`, `fee-currencies` directly and
  diffed every address against `contracts.md` and `network-info.md`: all 24 core protocol
  mainnet contracts, the 11-contract Sepolia core subset, all 31 L1 mainnet + 7 tracked L1
  Sepolia contracts, Uniswap V3 (14) and V4 (7) mainnet contracts, all 15 Mento stablecoins and
  20 external/third-party stablecoins, unchanged from 2026-12-07. The live `stablecoin-contracts`
  page now lists every third-party stablecoin inline (mainnet + Sepolia columns) instead of
  only via the `build-with-local-stablecoin` cross-link this file's note previously assumed —
  a docs.celo.org presentation change, not a fact change; USA₮'s feeCurrency-adapter
  (`0x0357EE22…`) vs. token-address (`0xD2ab3C9A…`) pair, the one easy-to-transpose case,
  double-checked line by line against the live `fee-currencies` page and still matches. Also
  re-confirmed (not new drift, same gap noted 2026-12-07): the live `core-contracts`/
  `l1-contracts` Sepolia tables and the live Uniswap V4 page carry more testnet addresses
  (`EpochManagerEnabler`, `FeeHandler`, `ScoreManager`, several L1 Sepolia Impl addresses, a
  Uniswap V4 Celo Sepolia deployment) than this file's curated testnet subset tracks — still
  out of scope, not flagged as drift.
- **2026-12-07: re-verified, no drift.** Fetched `core-contracts`,
  `l1-contracts.md`, `uniswap-contracts.md`, `stablecoin-contracts.md`
  directly and diffed every address against `contracts.md`: all 24 core
  protocol mainnet contracts (incl. `StableTokenBRL`), the 11-contract
  Sepolia core subset, all 31 L1 mainnet + 7 tracked L1 Sepolia contracts,
  Uniswap V3 (14) and V4 (7) mainnet contracts, all 15 Mento stablecoins and
  20 external/third-party stablecoins, unchanged from 2026-11-23.
- **2026-11-23: re-verified, no drift.** Raw-fetched `core-contracts.md`,
  `l1-contracts.md`, `uniswap-contracts.md`, `stablecoin-contracts.md`
  directly and diffed every address against `contracts.md`: all 24 core
  protocol mainnet contracts, the 11-contract Sepolia core subset, all 31
  L1 mainnet + 7 tracked L1 Sepolia contracts, Uniswap V3 (14) and V4 (7)
  mainnet contracts, all 15 Mento stablecoins and 20 external/third-party
  stablecoins, unchanged from 2026-11-16.
- **2026-11-16: re-verified, no drift.** Raw-fetched `core-contracts.md`,
  `l1-contracts.md`, `uniswap-contracts.md`, `stablecoin-contracts.md`
  directly and diffed every address against `contracts.md`: all 24 core
  protocol mainnet contracts, the 11-contract Sepolia core subset, all 31
  L1 mainnet + 7 tracked L1 Sepolia contracts, Uniswap V3 (14) and V4 (7)
  mainnet contracts, all 15 Mento stablecoins and 20 external/third-party
  stablecoins (mainnet + tracked testnet, including the cREAL Sepolia row
  added 2026-11-02), unchanged from 2026-11-02.
- **2026-11-02: re-verified, no drift.** Raw-fetched `core-contracts.md`,
  `l1-contracts.md`, `uniswap-contracts.md`, `stablecoin-contracts.md`
  directly and diffed every address: all 24 core protocol mainnet
  contracts, the 11-contract Sepolia core subset, all 31 L1 mainnet +
  7 tracked L1 Sepolia contracts, Uniswap V3 (14) and V4 (7) mainnet
  contracts, all 15 Mento stablecoins and 20 external/third-party
  stablecoins (mainnet + tracked testnet), unchanged from 2026-10-26.
- **2026-10-26: re-verified, no drift.** Spot-checked mainnet core,
  Mento, L1, and Uniswap V3/V4 addresses plus the Sepolia core/Mento/
  legacy-token subset against the live pages again — all unchanged from
  the 2026-10-19 re-verification below.
- **No address drift this run.** Re-verified address-by-address against
  live `core-contracts`, `stablecoin-contracts`, `l1-contracts`,
  `uniswap-contracts`: all 24 core protocol mainnet contracts, all 15 Mento
  stablecoins (mainnet + testnet), all 20 external/third-party stablecoins
  (mainnet; case-only differences on a handful are checksum formatting, not
  address changes — same as last run), all 31 L1 mainnet contracts + the
  7 tracked L1 Sepolia contracts, all Uniswap V3 (14) and V4 (7) mainnet
  contracts, and the 11-contract Sepolia core-protocol subset, unchanged.
- **Resolved from last run's flag:** the 2026-08-24 snapshot flagged
  Sepolia USDm/EURm as possibly colliding with the legacy cUSD/cEUR
  addresses in `contracts.md`. On inspection, `contracts.md` already has
  this correct (USDm/EURm and legacy cUSD/cEUR are four distinct, correctly
  separated testnet addresses) — matches the live `stablecoin-contracts`
  page exactly. No fix was needed; this flag is now closed.
- **Fixed this run:** `contracts.md`'s Testnet Tokens table was missing the
  legacy Celo Brazilian Real (cREAL) Sepolia address
  (`0x13d68A1Bf4a8cB7d9feF54EF70401871b666269c`, from the live
  `core-contracts` page's `StableTokenBRL` entry) — added, alongside the
  already-tracked legacy cUSD/cEUR testnet rows.
- Not tracked (pre-existing, out of scope, not new drift): several testnet-
  only core/L1 contracts (e.g. `EpochManagerEnabler`, `FeeHandler`,
  `ScoreManager` on Sepolia) and the new Uniswap V4 Celo Sepolia deployment
  exist live but were never part of this file's curated testnet subset —
  not flagged as drift, just noting the gap for a future scope decision.

## 3. Network info (`network-info.md`)

- Source: `docs.celo.org/learn/network/overview` (was `build-on-celo/network-overview`
  before 2026-10-06; `network-info.md`'s own "Source:" link and its
  fee-currencies cross-link were still on the old paths until this run —
  fixed, using source-1 data)
- Last verified: 2026-12-28 (previously 2026-12-07, 2026-11-23, 2026-11-16, 2026-11-02, 2026-10-26, 2026-10-19, 2026-10-05)
- **2026-12-28: re-verified by fetching both pages directly, no drift.**
  Chain IDs (42220 / 11142220), RPC (`forno.celo.org` /
  `forno.celo-sepolia.celo-testnet.org`), and the live `fee-currencies` page's full 20-token
  mainnet allowlist (7 named in this file + the other 13 Mento local-currency stablecoins named
  in prose) all match, unchanged from 2026-12-07. The live `fee-currencies` page now also
  publishes a full Celo Sepolia Testnet fee-currency table (not previously present as its own
  section) — not tracked by this file, same out-of-scope testnet gap noted in `contracts.md`'s
  section, not flagged as drift.
- **2026-12-07: re-verified by fetching both pages directly, no drift.**
  Chain IDs (42220 / 11142220, Sepolia), RPC (`forno.celo.org`), and the
  live `fee-currencies` page's full 20-token mainnet allowlist (7 named in
  this file + the other 13 Mento local-currency stablecoins named in prose)
  all match, unchanged from 2026-11-23.
- **2026-11-23: re-verified by raw-fetching both pages' `.md` source
  directly, no drift.** Chain IDs (42220 / 11142220), RPC
  (`forno.celo.org`), and the live `fee-currencies` page's full 20-token
  mainnet allowlist (7 named in this file + the other 13 Mento
  local-currency stablecoins named in prose) all match, unchanged from
  2026-11-16.
- **2026-11-16: re-verified by raw-fetching both pages' `.md` source
  directly, no drift.** Chain IDs (42220 / 11142220), RPC
  (`forno.celo.org`), and the live `fee-currencies` page's full 20-token
  mainnet allowlist (7 named in this file + the other 13 Mento
  local-currency stablecoins named in prose) all match, unchanged from
  2026-11-02.
- **2026-11-02: re-verified by raw-fetching both pages' `.md` source
  directly, no drift.** Chain IDs (42220 / 11142220), RPC
  (`forno.celo.org`), and the live `fee-currencies` page's full 20-token
  allowlist (7 named in this file + the other 13 Mento local-currency
  stablecoins named in prose) all match, unchanged from 2026-10-26.
- **2026-10-26: re-verified by raw-fetching both pages' `.md` source
  directly, no drift.** Chain IDs, RPC, and all 7 named fee-currency
  addresses plus the 15 Mento fee-currencies match. The live page still
  doesn't carry block time / L2 stack / data availability / fault-proof /
  migration-date facts that `network-info.md` states — consistent with
  the already-known fee-currency-table drop below, not new; nothing
  contradicts those facts, so left as-is.
- Mainnet chain ID: `42220`; Sepolia testnet chain ID: `11142220` — unchanged
- Public RPC: `https://forno.celo.org` — unchanged
- **No fact drift.** The live page (now at `learn/network/overview`) still
  only covers chain IDs / RPC / explorers, no fee-currency table — the
  canonical source for those stays `docs.celo.org/build/tools/contracts/fee-currencies`
  (was `tooling/contracts/fee-currencies`). All 7 named fee-currency
  addresses (USDm, EURm, USDC, USD₮, USA₮, WETH, XAUt0) re-verified
  against the live `fee-currencies` page at its current path, unchanged.
  The `FeeCurrencyDirectory` address itself isn't printed on that page (it
  only names the directory as the allowlist source) — unchanged from
  `contracts.md`'s tracked value, not independently re-confirmed there
  this run; same as last run.

## 4. Ecosystem / TVL (`ecosystem.md`)

- Source: DefiLlama (`api.llama.fi/protocols`, `api.llama.fi/protocol/<slug>`),
  docs.celo.org, celo.org/ecosystem
- Last verified: 2026-12-28 (TVL methodology corrected 2026-10-16)
- **2026-12-28: re-verified against `api.llama.fi/protocols` `chainTvls.Celo`.** Most tracked
  figures moved well under 2× versus last-recorded values (Textile FX $807K → $871K, Uniswap V3
  $3.20M → $3.19M, Aave V3 $2.55M → $2.26M, Mento V2 $903K → $902K, stCELO $786K → $791K,
  Ubeswap V2 $798K → $630K, Uniswap V4 $739K → $764K, Feather $463K → $461K, Morpho Blue $464K →
  $465K, Mento V3 $529K → $490K, Curve DEX $273K → $152K, TheDeep $241K → $233K, ICHI $221K →
  $213K, Untangled Vault $144K → $144K) — `ecosystem.md` not edited for TVL figures this run.
  AutoRange ($35.0K) and Velodrome V3 ($30.4K) stay below/at the floor.
  **New needs-review finding: Superfluid and SushiSwap both zero-crossed.** Superfluid's
  Celo TVL went $427K → **$0**, SushiSwap's went $186K → **$0** — both confirmed as the key
  `chainTvls.Celo` present with value `0` (not absent/`None`), both still list `Celo` in their
  `chains` array, neither is flagged `deadUrl`. This is the file's own zero-cross trigger, but
  given this exact signal shape (zero/`deadUrl`/empty-chains on DefiLlama while the protocol is
  still demonstrably live) has been a confirmed DefiLlama false positive before for this file
  (Toucan, UNCX Network V3's pre-10-16 TVL-field bug), left in `ecosystem.md`'s DEXes and
  Payments & Streaming tables unchanged pending a human call — real TVL drain vs. a DefiLlama
  attribution gap for Celo specifically — rather than removed on this run's own say-so. Moola
  Market (~$674K) and Autofarm (~$10.5K, `deadUrl: true`) remain excluded/unresolved — unchanged,
  not re-flagged. Toucan Protocol still shows `chains: []`/`deadUrl: true` — same unresolved
  flag as 2026-11-23/2026-12-07, not new. LayerZero V2 now shows ~$488K Celo TVL (was ~$549K),
  still pending the same human categorization call — not new.
- **2026-12-07: re-verified against `api.llama.fi/protocols`
  `chainTvls.Celo`.** No tracked figure crossed the 2×/zero-cross threshold
  versus last-recorded values (Textile FX $936K → $807K, Uniswap V3 $3.16M →
  $3.20M, Aave V3 $2.67M → $2.55M, Mento V2 $999K → $903K, stCELO $872K →
  $786K, Ubeswap V2 $878K → $798K, Uniswap V4 $731K → $739K, Feather $487K →
  $463K, Morpho Blue $475K → $464K, Mento V3 $514K → $529K, Superfluid $461K
  → $427K, Curve DEX $273K → $273K, TheDeep $243K → $241K, ICHI $222K →
  $221K, SushiSwap $197K → $186K, Untangled Vault $144K → $144K) —
  `ecosystem.md` not edited for TVL figures this run. AutoRange ($35.5K) and
  Velodrome V3 ($30.3K) stay below/at the floor. Moola Market (~$736K) and
  Autofarm (~$10.5K, `deadUrl: true`) remain excluded/unresolved — unchanged,
  not re-flagged. Toucan Protocol still shows `chains: []`/`deadUrl: true` —
  same unresolved flag as 2026-11-23, not new. LayerZero V2 still shows
  ~$549K Celo TVL, still pending the same human categorization call — not
  new.
- **2026-11-23: re-verified against `api.llama.fi/protocols`
  `chainTvls.Celo`.** No tracked figure crossed the 2×/zero-cross threshold
  versus last-recorded values (Textile FX $1.31M → $936K, Uniswap V3 $3.39M
  → $3.16M, Aave V3 $2.45M → $2.67M, Mento V2 $1.07M → $999K, stCELO $932K
  → $872K, Ubeswap V2 $727K → $878K, Uniswap V4 $764K → $731K, Feather $500K
  → $487K, Morpho Blue $487K → $475K, Mento V3 $531K → $514K, Superfluid
  $434K → $461K, Curve DEX $273K → $273K, TheDeep $247K → $243K, ICHI $226K
  → $222K, SushiSwap $199K → $197K, Untangled Vault $144K → $144K) —
  `ecosystem.md` not edited for TVL figures this run. AutoRange ($43K) and
  Velodrome V3 ($31K) stay below/at the floor. Moola Market (~$955K) and
  Autofarm (~$11.1K, `deadUrl: true`) remain excluded/unresolved per the
  2026-10-16/2026-11-16 decisions — unchanged, not re-flagged.
  **New needs-review finding: Toucan Protocol** now shows `chains: []` on
  DefiLlama — no chain attribution at all, not just a `deadUrl` flag (which
  is what triggered the 2026-10-28 false-positive correction for this same
  protocol). `toucan.earth` is still blocked outright by this sandbox's
  egress proxy, so reachability can't be independently confirmed here.
  Given the prior false-positive history for this exact protocol, left in
  `ecosystem.md`'s RWA table unchanged pending a human check from an
  unrestricted network — this could be a real delisting or another
  DefiLlama data-quality artifact for Toucan specifically.
  **Unresolved from last run, unchanged: LayerZero V2** now shows ~$576K
  Celo TVL (still Bridge category, still no fitting DeFi-Protocols-table
  row) — still pending a human categorization call, not re-flagged as new.
- **2026-11-16: re-verified against `api.llama.fi/protocols`
  `chainTvls.Celo`.** No tracked figure crossed the 2×/zero-cross threshold
  versus last-recorded values (Textile FX $1.31M → $985K, Uniswap V3 $3.64M
  → $3.39M, Aave V3 $2.39M → $2.45M, Mento V2 $1.33M → $1.07M, stCELO
  $1.16M → $932K, Ubeswap V2 $780K → $727K, Feather $600K → $500K, Morpho
  Blue $590K → $487K, Mento V3 $510K → $531K, Superfluid $386K → $434K,
  Curve DEX $273K → $273K, TheDeep $249K → $247K, ICHI $227K → $226K,
  SushiSwap $215K → $199K, Untangled Vault $144K → $144K, Toucan $159K →
  $156K still `deadUrl: true`/confirmed-live-false-positive per the
  2026-10-28 correction) — `ecosystem.md` not edited for TVL figures this
  run. AutoRange ($45K) and Velodrome V3 ($32K) stay below/at the floor.
  Moola Market (~$988K) remains excluded per the 2026-10-16 decision —
  unchanged, not re-flagged.
  **New needs-review finding: LayerZero V2** now shows ~$549K Celo TVL
  (category "Bridge", live site, `deadUrl: null`) — clears the ~$100K floor
  but doesn't fit any existing DeFi-Protocols-table category (the file's
  Infrastructure → Bridges section already links LayerZero as a docs
  reference, not a TVL entry). Not added — PR body flags it for a human
  categorization call.
  **New needs-review finding: Autofarm** (already tracked in the Yield &
  Liquidity Management table) now shows `deadUrl: true` on DefiLlama;
  `autofarm.network` is blocked outright by this sandbox's egress proxy so
  reachability can't be independently confirmed here. Left in `ecosystem.md`
  unchanged pending a human check, same bar as the Moola Market/Mobius Money
  calls below.
  **Resolved, no action: Uniswap V4's DefiLlama `chains` list now includes
  Celo** (previously omitted per the 2026-11-02 note below) — DefiLlama is
  now attributing Celo TVL (~$764K) to it correctly; closes that
  observation.
- **2026-11-02: re-verified against `api.llama.fi/protocols`
  `chainTvls.Celo`, no figure crossed the 2× or zero-cross threshold —
  no action.** Textile FX $1.35M → $1.31M, Uniswap V3 $3.68M → $3.64M,
  Aave V3 $3.01M → $2.39M, Mento V2 $1.41M → $1.33M, stCELO $1.28M →
  $1.16M, Ubeswap V2 $788K → $780K, Feather $551K → $600K, Morpho Blue
  $541K → $590K, Mento V3 $508K → $510K, Superfluid $444K → $386K, Curve
  DEX $272K → $273K, TheDeep $252K → $249K, ICHI $230K → $227K, SushiSwap
  $218K → $215K, Untangled Vault $144K → $144K, Toucan $159K → $159K
  (still live per the 2026-10-28 review correction, `deadUrl` stays a
  DefiLlama false positive). AutoRange ($55K) and Velodrome V3 ($79K)
  stay below/at the floor. Moola Market ($1.08M, still unreachable from
  this sandbox) and Mobius Money ($343K, still `deadUrl: true`) remain
  excluded per the 2026-10-16 decision — unchanged, nothing new to
  re-flag. No protocol newly crossed the ~$100K floor that isn't already
  tracked above it. `ecosystem.md` itself was not edited this run (no
  figure moved enough to warrant it, per this file's own >2×/zero-cross
  rule).
- **2026-10-26: Textile FX TVL refreshed.** Read `chainTvls.Celo` directly
  from the bulk `/protocols` response (no need to hit `/protocol/<slug>`
  individually — that response already carries the per-chain breakdown):
  ~$860K → **~$1.35M** (reviewer independently confirmed $1,346,979 on
  `api.llama.fi/protocols` at review time). Updated in `ecosystem.md`.
  Everything else already tracked above the ~$100K floor checked
  unchanged in substance (Uniswap V3 $3.68M, Aave V3 $3.01M, Mento V2
  $1.41M, stCELO $1.28M, Ubeswap V2 $788K, Feather $551K, Morpho Blue
  $541K, Mento V3 $508K, Superfluid $444K, Curve DEX $272K, TheDeep
  $252K, ICHI $230K, SushiSwap $218K, Untangled Vault $144K) — no numbers
  cited for these to go stale. AutoRange ($55K) and Velodrome V3 ($81K)
  stay below/at the floor; Mobius Money ($345K, still `deadUrl: true`)
  stays excluded.
- **2026-10-26: Toucan Protocol checked, false positive — no action.**
  DefiLlama shows `deadUrl: true` and an empty `url` for it (Celo TVL
  still ~$159K), the same signal that excluded Mobius Money/Prime
  Protocol on 2026-10-16. This sandbox's egress proxy blocks
  `toucan.earth` outright (confirmed with a retry), so an earlier push of
  this branch flagged it as needs-review rather than guessing. The
  2026-10-28 reviewer checked from an unrestricted network and found
  `toucan.earth` returns 200 with a live site ("Carbon credit market
  infrastructure") — DefiLlama's `deadUrl` flag is wrong for this one.
  Toucan stays in `ecosystem.md`'s RWA table unchanged; this flag is now
  closed.
- **2026-10-19: no TVL-driven addition or removal.** Pulled
  `currentChainTvls.Celo` for all 85 DefiLlama protocols listing Celo as a
  chain, plus every protocol this file already tracks. Nothing currently
  listed has dropped off DefiLlama's Celo chain list or fallen out of its
  category; nothing crossing the ~$100K Celo-TVL floor is missing from the
  file (the two candidates that do clear it, Moola Market ~$1.12M and
  Mobius Money ~$350K, are the same two already excluded as of the
  2026-10-16 review for an unreachable site — unchanged this run, not
  re-flagged below since nothing new to decide).
- **Finding: `ecosystem.md`'s own docs.celo.org cross-links were stale**
  (`tooling/*` and `build-on-celo/*` paths, pre-dating the 2026-10-06
  restructuring that `docs-map.md` already captured) — missed by the
  2026-10-16 run, which only fixed `minipay-docs-map.md`'s links. Fixed
  using source-1 data: all Oracles/Indexers/Bridges/Wallets/SDK/Dev-env
  links moved to `build/tools/*`, the stablecoin-build-guide link to
  `build/build-with-local-stablecoin`, the MiniPay quickstart links
  consolidated to the single `build/mini-apps/overview` page (the separate
  quickstart/code-library/deeplinks pages they pointed at no longer exist,
  per `docs-map.md`), and the AI & Agent Infrastructure links to
  `build/agents/*`. Two rows pointed at pages confirmed gone outright
  (not moved) rather than just renamed — "Thirdweb SDK" under Developer
  SDKs & Libraries, and "Agent Skills" under AI & Agent Infrastructure —
  dropped, each with a one-line note, matching how `docs-map.md` already
  treats both removals.
- **Observed, no action: Uniswap V4's DefiLlama `chains` list omits
  Celo.** `/protocols` shows `uniswap-v4`'s tracked chains without Celo,
  even though `contracts.md`'s Uniswap V4 mainnet addresses were
  independently re-verified live against `docs.celo.org` this same run
  (section 2) — so the V4 deployment itself is real, DefiLlama simply
  isn't attributing TVL to it on this chain yet. `ecosystem.md` already
  lists Uniswap V4 on the strength of the docs.celo.org contract listing,
  not DefiLlama, so this is a DefiLlama coverage gap, not an ecosystem fact
  to change — noted for whoever next wonders why a TVL-sourced lookup
  for "uniswap-v4" comes back chainless.
- **Added and kept** (DefiLlama-listed on Celo, verified against
  `currentChainTvls.Celo`, above the ~$100K floor): Textile FX (DEX,
  ~$860K TVL on Celo).
- **Added on 2026-10-05, removed on 2026-10-16 review** (the original
  figures were each protocol's total cross-chain `.tvl`, not its Celo
  share — see the correction note at the top of this file): vfat.io
  (Celo TVL is actually ~$14.8K, not ~$39.7M), Prime Protocol (~$237, not
  ~$353K, and DefiLlama marks its URL dead), AutoRange (~$64K, not
  ~$504K), UNCX Network V3 (**$0 on Celo**, not ~$34M — it has no Celo
  TVL at all; the original number was its cross-chain total).
- **Considered, not added:** Mobius Money — real Celo TVL (~$349K) but its
  domain (`mobius.money`) now redirects to an unrelated site and DefiLlama
  marks its URL dead; same bar as Moola Market below.
- **Needs review (PR body only — not written into `ecosystem.md` itself,
  per SKILL.md step 5):** Moola Market reappears in DefiLlama's Celo
  Lending list (~$1.09M-1.25M TVL across recent runs) after being removed
  from `ecosystem.md` in an earlier run for having an unreachable site.
  This sandbox's egress proxy still blocks `moola.market`/`mm.moola.market`
  outright (re-confirmed 2026-10-26), so site reachability can't be
  independently confirmed from here — but the 2026-10-16 reviewer checked
  from an unrestricted network and found `moola.market` returns 200 while
  `mm.moola.market` still doesn't connect. Leaving Moola out remains the
  right call; a human can swap in the working domain if they want it back
  in.
- Not re-added (TVL too low to distinguish from dead/test deployments,
  no action): Symmetric, DONASWAP V2, Tegisto, Poof Cash, Chee Finance, and
  ~15 other DefiLlama-listed Celo protocols under roughly $100K TVL on
  Celo specifically.
- Feather's DefiLlama category changed from "Lending" to "Risk Curators" —
  treated as a DefiLlama taxonomy change, not an ecosystem fact change; no
  action taken.
- Categories unchanged otherwise: DEXes (core list), Stablecoins, Liquid
  Staking, Derivatives, RWA, Payments/Streaming, Governance — all verified
  present on live DefiLlama with no removals.
- **Process note for future runs:** always read `currentChainTvls.Celo`
  from `api.llama.fi/protocol/<slug>`, never the `/protocols` list's
  `.tvl` field, when deciding whether a protocol's *Celo* footprint
  clears the inclusion floor — the aggregate field silently includes every
  other chain the protocol is deployed on.

## 5. Grant programs (`grants-funding.md`)

- Source: `www.celopg.eco/programs` (status changes frequently — this file
  is explicitly a stale-prone cache per its own header)
- **Not verified this run (third consecutive block)** — `celopg.eco` is
  blocked by this sandbox's network egress proxy (gateway 403 to CONNECT
  via curl; `getaddrinfo ENOTFOUND` via WebFetch) — an org policy denial,
  not a site-side failure. Same blocker as 2026-08-24 (then a 403) and
  2026-10-05 (then `EGRESS_BLOCKED`/403). Its `docs.celo.org` cross-link
  was still fixed this run using source-1 data (see top of file) — that is
  not a celopg.eco re-verification.
- Currently-Live programs tracked (as of 2026-05-18, unverified since):
  Proof of Ship S2 (file itself now also independently notes Proof of Ship
  has been sunset — contradicts its own "Live" framing, pre-existing
  inconsistency, not new), Prezenti Anchor Round (through 2026-06-30),
  Prezenti Frontier Pool S2 (through 2026-06-30), GoodBuilders Season 3
  (through 2026-05-18), Celo Builder Fund (year-round through 2026-12-31),
  plus Agents at Work Hackathon and Prezenti Season 3 added since.
- Note: several of the above end dates are now well in the past relative to
  this run (2026-10-19) — very likely flipped to "Past" but still
  unconfirmed three runs running. Re-check status as soon as celopg.eco is
  reachable from this environment — this is the third consecutive blocked
  attempt; worth raising as an environment/allowlist issue if a fourth
  occurs.
- **2026-10-26: fourth consecutive blocked attempt** — same `403
  connect_rejected`, confirmed with a retry. See the environment/
  allowlist flag at the top of this file.
- **2026-11-02: fifth consecutive blocked attempt.** Same `403
  connect_rejected` on both `www.celopg.eco` (301-redirects to the bare
  `celopg.eco`, which is itself blocked) and `celopg.eco` directly,
  confirmed with a retry. End dates below are now even further in the
  past; still unconfirmed.
- **2026-11-16: sixth consecutive blocked attempt.** Same `403
  connect_rejected` on `celopg.eco` (direct and via the `www.` redirect
  target), confirmed with a retry. End dates below are now six weeks
  further in the past than at the last confirmed check; still unconfirmed.
  Worth escalating as an environment/allowlist issue rather than
  re-attempting weekly — see the top-of-file note.
- **2026-11-23: seventh consecutive blocked attempt.** Same `403
  connect_rejected` on `celopg.eco` (direct, HTTP 403 "no rule or network
  setting allows this host"; `www.celopg.eco` 301-redirects to the blocked
  bare domain), confirmed with a retry. End dates below are now seven weeks
  further in the past than at the last confirmed check (2026-05-18); still
  unconfirmed. This is an environment/network-allowlist decision, not
  something a docs-watch run can route around — escalating rather than
  re-attempting weekly going forward, per the 2026-11-16 note.
- **2026-12-07: eighth consecutive blocked attempt.** Same `403 "no rule or
  network setting allows this host"` on `celopg.eco` (direct and via the
  `www.` redirect target), confirmed with a retry. Still unconfirmed since
  2026-05-18, as escalated on 2026-11-16 and 2026-11-23 — not re-attempting
  the underlying allowlist fix from here.
- **2026-12-28: ninth consecutive blocked attempt.** `www.celopg.eco` itself connects (HTTP/2,
  valid TLS) but 301-redirects to the bare `celopg.eco`, which is still `403 "no rule or network
  setting allows this host"` — same redirect-target block as every run since 2026-08-24,
  confirmed with a retry. End dates below are now over seven months in the past relative to
  this run; still unconfirmed. Not re-attempting the underlying allowlist fix from here, per the
  2026-11-16/2026-11-23 escalation note.

## 6. MiniPay docs (`minipay-docs-map.md`, `minipay-requirements.md`, `minipay-common-mistakes.md`)

- Source: `docs.minipay.xyz` (page tree, submission page, best-practices page,
  deeplinks page)
- **Not verified this run (second consecutive block)** — `docs.minipay.xyz`
  is blocked by this sandbox's network egress proxy (gateway 403 to
  CONNECT via curl; `getaddrinfo ENOTFOUND` via WebFetch, same as
  celopg.eco) — an org policy denial, not a site-side failure. Same
  blocker as the 2026-10-05 run; the 2026-09-10 run reached this source
  fine.
- Facts as last verified 2026-09-10 (unchanged below, not re-checked this
  run): page tree (Getting Started, Installation, Guides, Reference,
  Custom Methods), deeplinks (`add_cash`, `browse`, `discover`, `receipt`,
  `qr`, `invite_friends`, `balance`), submission URLs
  (`minipay.to/mini-apps`, `developer.minipay.to/mini-app-listing`), and
  the full listing-policy checklist cached in `minipay-requirements.md`
  (USDT mandatory, no non-native tokens, no CELO in UI, zero-click connect,
  no message signing, no address exposure, no arbitrary withdrawals,
  pre-flight balance check, UI copy rules, 360×640 viewport, SVG/WebP,
  PageSpeed score, URL/origin manifest, Celoscan verification + sample
  tx hashes, in-app support link, 24h SLA, footer legal/about links,
  operator disclaimer, whitelisting integrity, dependency security).
- Re-check all of this as soon as `docs.minipay.xyz` is reachable from this
  environment — this is now two consecutive blocked attempts for this
  source specifically.
- **2026-10-26: still blocked, and wider** — same `403 connect_rejected`
  for `docs.minipay.xyz`, confirmed with a retry, plus — new this run —
  `minipay.to`, `developer.minipay.to`, and `link.minipay.xyz` (the
  submission-form and deeplink hosts, previously reachable even while
  `docs.minipay.xyz` itself was blocked) are now also blocked. Facts
  below remain unchanged from 2026-09-10, three runs blocked running.
- **2026-11-02: still blocked, same hosts** — `docs.minipay.xyz`,
  `minipay.to`, `developer.minipay.to`, `link.minipay.xyz` all `403
  connect_rejected`, confirmed with a retry. Facts below remain unchanged
  from 2026-09-10, four runs blocked running.
- **2026-11-16: still blocked, same hosts** — `docs.minipay.xyz`,
  `minipay.to`, `developer.minipay.to`, `link.minipay.xyz` all `403
  connect_rejected`, confirmed with a retry. `askbots.ai` also still
  blocked. Facts below remain unchanged from 2026-09-10, five runs blocked
  running.
- **2026-11-23: still blocked, same hosts** — `docs.minipay.xyz`,
  `minipay.to`, `developer.minipay.to`, `link.minipay.xyz`, `askbots.ai` all
  `403 connect_rejected` ("no rule or network setting allows this host"),
  confirmed with a retry. Facts below remain unchanged from 2026-09-10, six
  runs blocked running.
- **2026-12-07: still blocked, same hosts** — `docs.minipay.xyz`,
  `minipay.to`, `developer.minipay.to`, `link.minipay.xyz`, `askbots.ai` all
  `403 "no rule or network setting allows this host"`, confirmed with a
  retry. Facts below remain unchanged from 2026-09-10, seven runs blocked
  running.
- **2026-12-28: still blocked, same hosts** — `docs.minipay.xyz`, `minipay.to`,
  `developer.minipay.to`, `link.minipay.xyz`, `askbots.ai` all `403 "no rule or network setting
  allows this host"`, confirmed with a retry. Facts below remain unchanged from 2026-09-10,
  eight runs blocked running.

## 7. wFIAT access (`wfiat-access.md`)

- Sources: x402 `/supported` + `/api/config`, `ramp.ripio.com/api/countries`,
  Textile `v2/rfq/levels?chainId=42220`, GeckoTerminal, LI.FI, Aave v3 Pool
  `getReservesList`, CapyFi Comptroller `eth_getCode` on Celo
- Last verified: 2026-10-22 for everything below (seeded from PR #92's
  checks). **2026-10-26: partially blocked.** `forno.celo.org` on-chain
  reads succeeded — Aave `getReservesList` and the CapyFi `eth_getCode`
  check both re-ran clean and match the facts below, unchanged — but
  every third-party API this section depends on (`api.x402.celo.org`,
  `ramp.ripio.com`, `bridge.ripio.com`, `api.textilecredit.com`,
  `api.geckoterminal.com`, `li.quest`) returned `403 connect_rejected`,
  confirmed with a retry. So the liquidity/route/x402-asset facts below
  are unverified this run and still dated 2026-10-22; no edits made —
  nothing contradicts them, there's just no live confirmation this time.
- **2026-11-02: same partial block.** `forno.celo.org` on-chain reads
  (Aave `getReservesList`, CapyFi `eth_getCode`) re-ran clean, decoded
  reserve list still USDC/USDT/EURm/USDm/CELO/WETH (no wFIAT), CapyFi
  Comptroller still returns no code — both unchanged from 2026-10-26.
  Every third-party API (`api.x402.celo.org`, `ramp.ripio.com`,
  `bridge.ripio.com`, `api.textilecredit.com`, `api.geckoterminal.com`,
  `li.quest`) still `403 connect_rejected`, confirmed with a retry.
  Liquidity/route/x402-asset facts below remain unverified, still dated
  2026-10-22.
- **2026-11-16: same partial block.** `forno.celo.org` on-chain reads
  re-ran clean and unchanged: Aave `getReservesList` decodes to
  `[USDC, USDT, EURm, USDm, CELO, WETH]` (no wFIAT), CapyFi Comptroller
  `eth_getCode` still returns `0x` (no code). Every third-party API
  (`api.x402.celo.org`, `x402.celo.org`, `ramp.ripio.com`,
  `bridge.ripio.com`, `api.textilecredit.com`, `api.geckoterminal.com`,
  `li.quest`) still `403 connect_rejected`, confirmed with a retry.
  Liquidity/route/x402-asset facts below remain unverified, still dated
  2026-10-22 — now four runs running without a live recheck.
- **2026-11-23: same partial block.** `forno.celo.org` on-chain reads
  re-ran clean and unchanged: Aave `getReservesList` decodes to
  `[USDC, USDT, EURm, USDm, CELO, WETH]`, CapyFi Comptroller `eth_getCode`
  still returns `0x`. Every third-party API (`api.x402.celo.org`,
  `x402.celo.org`, `ramp.ripio.com`, `bridge.ripio.com`,
  `api.textilecredit.com`, `api.geckoterminal.com`, `li.quest`) still `403
  connect_rejected`, confirmed with a retry. Liquidity/route/x402-asset
  facts below remain unverified, still dated 2026-10-22 — now five runs
  running without a live recheck.
- **2026-12-07: same partial block.** `forno.celo.org` on-chain reads
  re-ran clean and unchanged: Aave `getReservesList` decodes to
  `[USDC, USDT, EURm, USDm, CELO, WETH]` (no wFIAT), CapyFi Comptroller
  `eth_getCode` still returns `0x`. Every third-party API
  (`api.x402.celo.org`, `x402.celo.org`, `ramp.ripio.com`,
  `bridge.ripio.com`, `api.textilecredit.com`, `api.geckoterminal.com`,
  `li.quest`) still `403 "no rule or network setting allows this host"`,
  confirmed with a retry. Liquidity/route/x402-asset facts below remain
  unverified, still dated 2026-10-22 — now six runs running without a live
  recheck.
- **2026-12-28: same partial block.** `forno.celo.org` on-chain reads re-ran clean and
  unchanged: Aave `getReservesList` decodes to `[USDC, USDT, EURm, USDm, CELO, WETH]`, CapyFi
  Comptroller `eth_getCode` still returns `0x`. Every third-party API (`api.x402.celo.org`,
  `x402.celo.org`, `ramp.ripio.com`, `bridge.ripio.com`, `api.textilecredit.com`,
  `api.geckoterminal.com`, `li.quest`) still `403 "no rule or network setting allows this
  host"`, confirmed with a retry. Liquidity/route/x402-asset facts below remain unverified,
  still dated 2026-10-22 — now seven runs running without a live recheck.
- x402 mainnet assets: USDC, USDT, USAT (eip3009); wARS, wBRL, wMXN, wCOP,
  wPEN, wCLP, cNGN (permit2). `eip2612GasSponsoring`: true for the six
  wFIAT, false for cNGN and the eip3009 assets.
- Ripio Ramp countries: AR, BR, MX, CO. PE and CL → "Country not supported".
  Celo (42220) offers CELO, USDC, USDT and all six wFIAT.
- Textile Celo buy side (USDT → token): wARS non-zero (tens of USDT), wBRL
  ~87.7k USDT, wCOP ~5.1k USDT, wMXN zero. wPEN, wCLP not listed.
- LI.FI same-chain route from USDT: wARS, wBRL yes; wMXN, wCOP, wPEN, wCLP no.
- Celo DEX pools: wARS (Uniswap v3/v4), wBRL (Uniswap v3/v4); none for the
  other four.
- Aave v3 Celo reserves: USDC, USDT, WETH, USDm, CELO, EURm (no wFIAT).
  CapyFi Comptroller `0x0b9af1fd73885aD52680A1aeAa7A3f17AC702afA` on Celo:
  no code.

## 8. Docs freshness run (`celo-org/docs` monthly workflow)

- Source: `gh pr list -R celo-org/docs --search "head:freshness/<YM>" ...` and
  `gh issue list -R celo-org/docs --search "Docs freshness in:title" ...`, per SKILL.md
- **Not checkable this run (first attempt) — this session's GitHub access is scoped to
  `celo-org/celopedia-skills` only.** `gh api repos/celo-org/docs/...` returns "GitHub access
  to this repository is not enabled for this session"; a `gh api search/issues` query scoped to
  `repo:celo-org/docs` with `"Docs freshness" in:title` ran (search isn't blocked the same way)
  but returned zero hits, which isn't conclusive given the direct-access denial — it could mean
  no freshness PR/issue exists for December 2026 yet, or that search can't see this private/
  scoped repo either. Not resolved by attaching the repo via `add_repo`, since that would widen
  this session's GitHub scope beyond what it's been given — flagged in this run's PR instead for
  a human to either grant this session (or docs-watch's environment) read access to
  `celo-org/docs`, or re-route this check through a tool that already has it.
- Re-check as soon as this session (or whatever runs docs-watch) can read `celo-org/docs`.
