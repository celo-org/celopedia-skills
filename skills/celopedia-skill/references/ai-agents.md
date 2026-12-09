# AI Agent Infrastructure on Celo

> Sources: docs.celo.org/build/agents/*, celo-org/agent-skills

Celo is positioning itself as the payments and trust layer for AI agents — sub-cent fees, 1-second finality, native stablecoins, and purpose-built protocols for agent identity, reputation, and payments.

---

## ERC-8004: Agent Trust Protocol

A trust framework for AI agents with three on-chain registries: Identity, Reputation, and Validation.

**Reference**: https://eips.ethereum.org/EIPS/eip-8004 | https://www.8004.org

### Contract Deployments

| Registry | Celo Mainnet | Celo Sepolia |
|----------|-------------|--------------|
| Identity | `0x8004A169FB4a3325136EB29fA0ceB6D2e539a432` | `0x8004A818BFB912233c491871b3d84c89A494BD9e` |
| Reputation | `0x8004BAa17C55a88189AE136b182e5fdA19dE9b63` | `0x8004B663056A597Dffe9eCcC1965A193B7388713` |

**Validation Registry**: part of the ERC-8004 spec, but the official contracts repo (https://github.com/erc-8004/erc-8004-contracts) lists only the Identity and Reputation registries for Celo and marks the Validation section as still being revised. Do not give a Celo Validation Registry address. Check the repo before building on it.

**SDK**: `npm install @chaoschain/sdk` / `pip install chaoschain-sdk`

### Protocol Stack

```
Application Layer (your agent)
    ↓
Trust Layer (ERC-8004: identity + reputation + validation)
    ↓
Payment Layer (x402: HTTP-native micropayments)
    ↓
Communication Layer (A2A protocol, MCP)
```

### Identity Registry

Agents register as ERC-721 NFTs with metadata URI. Each agent gets a unique `agentId` (token ID).

**Key functions:**

| Function | Description |
|----------|-------------|
| `register()` | Register agent, returns agentId |
| `register(string agentURI)` | Register with metadata URI |
| `register(string agentURI, MetadataTuple[])` | Register with URI + metadata |
| `setAgentURI(uint256 agentId, string uri)` | Update metadata URI |
| `setMetadata(uint256 agentId, MetadataTuple[])` | Set key-value metadata |
| `getMetadata(uint256 agentId, string key)` | Read metadata value |
| `getAgentWallet(uint256 agentId)` | Get agent's payment wallet |
| `setAgentWallet(uint256 agentId, address wallet, uint256 deadline, bytes sig)` | Set payment wallet (requires signature) |
| `isAuthorizedOrOwner(uint256 agentId, address addr)` | Check authorization |
| `tokenURI(uint256 agentId)` | Get full metadata URI |
| `ownerOf(uint256 agentId)` | Get agent owner |

**Agent metadata format (spec-compliant):**

```json
{
  "type": "https://eips.ethereum.org/EIPS/eip-8004#registration-v1",
  "name": "MyAgent",
  "description": "An AI agent that...",
  "image": "ipfs://...",
  "services": [
    { "name": "A2A", "endpoint": "https://example.com/.well-known/agent.json" },
    { "name": "MCP", "endpoint": "https://example.com/mcp" },
    { "name": "web", "endpoint": "https://example.com" }
  ],
  "supportedTrust": ["reputation", "validation", "tee"]
}
```

> ⚠️ This format follows the **current** EIP-8004 spec. Older examples (including earlier versions of this file) used `"type": "Agent"`, an `endpoints` array, and a `url` field per entry — all three now trigger validation warnings. See **Metadata Compliance** below before registering.

### Reputation Registry

On-chain feedback system. Any address can give feedback to any registered agent (self-feedback blocked).

**Key functions:**

| Function | Description |
|----------|-------------|
| `giveFeedback(uint256 agentId, int128 value, uint8 valueDecimals, bytes32 tag1, bytes32 tag2, string endpoint, string feedbackURI, bytes32 feedbackHash)` | Submit feedback |
| `revokeFeedback(uint256 agentId, uint256 feedbackIndex)` | Revoke previous feedback |
| `readFeedback(uint256 agentId, address client, uint256 index)` | Read specific feedback |
| `readAllFeedback(uint256 agentId, address[] clients)` | Read all feedback from clients |
| `getSummary(uint256 agentId, address[] clientAddresses)` | Get aggregated summary (count, sum, decimals) |
| `appendResponse(uint256 agentId, address client, uint256 feedbackIndex, string responseURI)` | Agent responds to feedback |
| `getClients(uint256 agentId)` | Get all clients who gave feedback |

**Standard feedback tags:** `starred` (0-100), `uptime` (%), `successRate` (%), `responseTime` (ms), `reachable` (boolean).

### Registration Example

```typescript
import { createWalletClient, custom } from "viem";
import { celo } from "viem/chains";

const IDENTITY_REGISTRY = "0x8004A169FB4a3325136EB29fA0ceB6D2e539a432";

const client = createWalletClient({
  chain: celo,
  transport: custom(window.ethereum),
});

// Register agent with metadata URI
const txHash = await client.writeContract({
  address: IDENTITY_REGISTRY,
  abi: identityRegistryABI,
  functionName: "register",
  args: ["ipfs://QmYourAgentMetadata"],
});
```

### Metadata Compliance (avoid validation warnings)

Registering an agent runs metadata through a validator (e.g. 8004scan). The four most common warnings — and their fixes — all come from following an outdated metadata shape:

| Warning | Cause | Fix |
|---------|-------|-----|
| **`type` — invalid value `Agent`** | The `type` field expects the spec's versioned registration identifier, not a freeform label | Set `type` to `"https://eips.ethereum.org/EIPS/eip-8004#registration-v1"` |
| **`services` — deprecated `endpoints` field** | EIP-8004 renamed `endpoints` → `services` | Rename the array to `services` |
| **`services` — missing `endpoint` field** | Each service entry now keys its URL on `endpoint`, not `url` | Use `{ "name": "...", "endpoint": "..." }` per entry |
| **`agentURI` — not content-addressed** | An `https://` metadata URI can be silently mutated after registration; the validator can't detect tampering | Pin metadata to IPFS and register an `ipfs://` URI (the CID *is* the integrity check). `data:` base64 URIs (fully on-chain) are also content-addressed |

**Fully compliant metadata example:**

```json
{
  "type": "https://eips.ethereum.org/EIPS/eip-8004#registration-v1",
  "name": "MyAgent",
  "description": "An AI agent that executes USDT payments on Celo.",
  "image": "ipfs://bafybeib.../logo.png",
  "services": [
    { "name": "A2A", "endpoint": "https://myagent.xyz/.well-known/agent.json", "version": "1.0" },
    { "name": "MCP", "endpoint": "https://myagent.xyz/api/mcp" },
    { "name": "web", "endpoint": "https://myagent.xyz" }
  ],
  "supportedTrust": ["reputation", "validation"]
}
```

**`services` field reference:**
- `name` (required) — the service type. Common values: `web`, `A2A`, `MCP`, `OASF`, `ENS`, `DID`, `email`.
- `endpoint` (required) — the service URI or address (replaces the old `url`).
- `version` (optional, SHOULD) — service version string.
- `skills` / `domains` (optional) — only for `OASF` services.

**Why content-addressing matters.** With `ipfs://`, the CID is derived from the content, so any change to the metadata produces a different CID — tampering is impossible to hide. With `https://`, the host can swap the metadata after registration and no one can prove it changed (unless you separately commit a hash). For agents whose reputation depends on stable identity, pin to IPFS.

**Compliance checklist before calling `register()`:**
- [ ] `type` is the `#registration-v1` spec URI, not `"Agent"`
- [ ] `services` (not `endpoints`), each entry has `name` + `endpoint` (not `url`)
- [ ] `agentURI` passed to `register()` is `ipfs://` or `data:` (content-addressed), not `https://`
- [ ] Metadata pinned to a persistent IPFS provider (so the CID stays resolvable)

**Further reading:** EIP-8004 spec (https://eips.ethereum.org/EIPS/eip-8004) · best-practices guide (https://best-practices.8004scan.io).

---

## x402: HTTP-Native Micropayments

Protocol enabling pay-per-request APIs using HTTP 402 status code and stablecoin payments.

**Reference**: https://www.x402.org | https://github.com/x402-foundation/x402

### How It Works

1. Client sends request to protected endpoint
2. Server returns `402 Payment Required` with payment requirements
3. Client signs a stablecoin payment
4. Client retries with a `PAYMENT-SIGNATURE` header containing the signed payment (`X-PAYMENT` in x402 v1)
5. Server verifies payment via facilitator
6. Server settles on-chain and delivers response

### Hosted Celo Facilitator (x402.celo.org) — default choice

Celo runs an official hosted x402 facilitator, so builders don't need to run their own verify/settle infrastructure. The facilitator **sponsors settlement gas** (buyers need no CELO) and **never custodies funds** — EIP-3009 `transferWithAuthorization` moves stablecoins buyer → seller directly inside the token contract.

| What | URL |
|------|-----|
| Dashboard (API key, credits, top-ups) | https://x402.celo.org |
| Mainnet facilitator API (`eip155:42220`) | https://api.x402.celo.org |
| Testnet facilitator API (`eip155:11142220`) | https://api.x402.sepolia.celo.org |
| **Full integration guide (agent-readable skill)** | https://x402.celo.org/SKILL.md |
| Live config (treasury, price, tokens, free credits) | https://x402.celo.org/api/config |

**Always fetch `https://x402.celo.org/SKILL.md` before writing integration code** — it carries the current, settlement-verified seller (`@x402/hono` / `@x402/express`) and buyer (`@x402/fetch`) code for this facilitator.

**Getting found:** a working 402 is invisible until it describes itself and is listed. Baseline for any Celo endpoint: the `bazaar` extension in the 402, an agent402.tools registration, an ERC-8004 identity, and a Buy catalog listing request. Coinbase's index and x402scan need an offer on a network they support. Full entry rules and a verified snippet: `x402-seller-discoverability.md`.

**Metering model** (snapshot of `/api/config` as of 2026-11-23 — confirm there, it changes): connect a wallet on the dashboard and sign a message (no gas) → API key with free starter credits (**100 mainnet** / 1,000 testnet). After the free credits, the config shows `pricePerTxMicro: 4000` (= $0.004 per settlement) and `feeBps: 30` (0.3% of payment value); the config describes the paid tier as gas at cost plus 0.3% of the payment value, from a prepaid balance (topped up on the dashboard) — check the dashboard for the exact current schedule. `/verify` and `/supported` are free and need no key.

**Integration gotchas for this facilitator:**

- Use the **v2 scoped `@x402/*` packages** (`@x402/hono` or `@x402/express` + `@x402/core` + `@x402/evm`; buyer: `@x402/fetch`). The legacy `x402-express` / `x402-fetch` packages have no Celo entry in their network enum and will not work.
- `@x402/evm`'s default-asset table **includes Celo** (`eip155:42220`: USDC since 2.21.0, USDT and USAT since 2.26.0), so a bare `price: "$0.01"` resolves to USDC. Pass the explicit price object to pin a different asset, or for any token outside that table (wFIAT, cNGN): `{ amount: "10000", asset: USDC_ADDRESS, extra: { name: "USDC", version: "2" } }` (string amounts in the token's base units; for 6-decimal USDC, `$0.01 = "10000"`). Check the installed `@x402/evm` version if a bare price throws: before 2.21.0 there is no Celo entry, and before 2.26.0 only USDC.
- Attach the API key with `HTTPFacilitatorClient({ createAuthHeaders })` as `X-API-Key` — it goes only to the facilitator, never to buyers or the browser.
- `payTo` is the **seller's own receiving wallet** — not the facilitator, not the buyer.
- **Token support**: USDC, USDT, and USAT settle via **EIP-3009**; all six Ripio wFIAT stablecoins (**wARS, wBRL, wMXN, wCOP, wPEN, wCLP**) and cNGN settle via **Permit2** (set `assetTransferMethod: "permit2"` in the route config), and **USDm / Mento locals are NOT supported** — Mento `StableTokenV2` implements only EIP-2612 `permit`, not EIP-3009. Testnet supports USDC only. See _Enabled tokens_ below; the live list is in `https://x402.celo.org/SKILL.md`. USDT's EIP-712 domain is `name: "Tether USD", version: "1"` (its `version()` method reverts).
- Test on Celo Sepolia first — testnet USDC from https://faucet.circle.com (buyers need no testnet CELO; gas is sponsored).

### Supported Tokens on Celo

| Token | Address | Decimals |
|-------|---------|----------|
| USDC | `0xcebA9300f2b948710d2653dD7B07f33A8B32118C` | 6 |
| USDT | `0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e` | 6 |
| USDm | `0x765DE816845861e75A25fCA122bb6898B8B1282a` | 18 |

**Enabled on the hosted Celo facilitator (mainnet, `eip155:42220`)** — snapshot from `https://api.x402.celo.org/supported` as of 2026-10-21; confirm there before shipping. Addresses for the USAT and Ripio rows are in [contracts.md](contracts.md).

| Token | Transfer method | Decimals |
|-------|-----------------|----------|
| USDC | EIP-3009 | 6 |
| USDT | EIP-3009 | 6 |
| USAT (shown as USA₮ in some partner copy) | EIP-3009 | 6 |
| wARS, wBRL, wMXN, wCOP, wPEN, wCLP (Ripio) | Permit2 — needs `assetTransferMethod: "permit2"` | 18 |
| cNGN | Permit2 — needs `assetTransferMethod: "permit2"`; no EIP-2612 `permit()`, so the payer sends `approve(Permit2, amount)` once (again when it runs out) and the route must not declare `eip2612GasSponsoring` | 6 |

Testnet (`eip155:11142220`): USDC only.

> ⚠️ **USDm / Mento local stablecoin caveat.** USDm — and the rest of the Mento family (EURm, BRLm, KESm, …; all `StableTokenV2`/`V3` implementations, verified on-chain) — implements EIP-2612 `permit` only, **not** EIP-3009 `transferWithAuthorization`. So Mento stablecoins do **not** work with the hosted Celo facilitator, whose engine implements EIP-3009 (USDC/USDT/USAT) and Permit2 for the Ripio wFIAT tokens and cNGN, but not a payment authorized by the token's own EIP-2612 `permit`. This matters for agents that price or settle in local currencies, e.g. FX and trading agents paying per request. Rule: **match the token to your facilitator's supported transfer methods**, and check a facilitator's `/supported` before pricing in a token. On the hosted Celo facilitator that is USDC/USDT/USAT plus the six Ripio wFIAT and cNGN (Permit2).

### Seller (Hono, hosted Celo facilitator)

Adapted from `https://x402.celo.org/SKILL.md`, which is the source of truth for this facilitator; re-check it before shipping. For Express, swap `@x402/hono` for `@x402/express`. The only custom piece is the facilitator client that attaches your API key. A runnable seller and buyer pair is at https://github.com/celo-org/x402-celo-example.

```bash
npm i @x402/hono @x402/core @x402/evm viem
```

```typescript
import { Hono } from "hono";
import { serve } from "@hono/node-server";
import { HTTPFacilitatorClient, type RoutesConfig } from "@x402/core/server";
import { paymentMiddleware, x402ResourceServer } from "@x402/hono";
import { ExactEvmScheme } from "@x402/evm/exact/server";
import { getAddress } from "viem";

const NETWORK = "eip155:11142220"; // Celo Sepolia (mainnet: eip155:42220, api.x402.celo.org)
const USDC = getAddress("0x01C5C0122039549AD1493B8220cABEdD739BC44E"); // Sepolia USDC

// The API key goes only to the facilitator, never to buyers or the browser.
const facilitator = new HTTPFacilitatorClient({
  url: "https://api.x402.sepolia.celo.org",
  createAuthHeaders: async () => {
    const h = { "X-API-Key": "YOUR_FACILITATOR_API_KEY" }; // placeholder: supply from your secret store
    return { verify: h, settle: h, supported: h };
  },
});

const server = new x402ResourceServer(facilitator);
server.register("eip155:*", new ExactEvmScheme());

// Typed, so `network` stays a CAIP-2 string instead of widening to `string`.
const routes: RoutesConfig = {
  "GET /premium": {
    accepts: [
      {
        scheme: "exact",
        network: NETWORK,
        payTo: getAddress(process.env.SELLER_PAY_TO!), // your own receiving wallet
        price: {
          amount: "10000", // $0.01 in USDC base units (6 decimals)
          asset: USDC,
          extra: { name: "USDC", version: "2" }, // EIP-712 domain for EIP-3009
        },
      },
    ],
    description: "Premium content",
  },
};

const app = new Hono();
app.use(paymentMiddleware(routes, server)); // routes first, then the server
app.get("/premium", (c) => c.json({ data: "this response cost $0.01" }));

serve({ fetch: app.fetch, port: 3000 });
```

What goes over the wire (x402 v2, [HTTP transport spec](https://github.com/x402-foundation/x402/blob/main/specs/transports-v2/http.md)): the server answers `402` with a `PAYMENT-REQUIRED` header holding the base64-encoded payment requirements (`scheme: "exact"` for a fixed price; `"upto"` caps a metered one). The client retries with a base64 `PAYMENT-SIGNATURE` header, and the server returns the settlement result in `PAYMENT-RESPONSE`. v1 used `X-PAYMENT` and `X-PAYMENT-RESPONSE`. For EIP-3009 tokens the signed authorization carries a random 32-byte `nonce` and a `validAfter`/`validBefore` window, and the token contract rejects a nonce it has already seen, so a captured payment cannot be replayed.

### Buyer (`@x402/fetch`)

The buyer needs a wallet holding the asset the seller prices in, no facilitator API key, and no CELO for gas on the hosted facilitator.

```bash
npm i @x402/fetch @x402/evm viem
```

```typescript
import { x402Client, wrapFetchWithPayment } from "@x402/fetch";
import { ExactEvmScheme } from "@x402/evm/exact/client";
import { privateKeyToAccount } from "viem/accounts";
import { getAddress } from "viem";

const buyerKey = "YOUR_BUYER_PRIVATE_KEY" as `0x${string}`; // placeholder: supply from your secret store
const account = privateKeyToAccount(buyerKey);
const NETWORK = "eip155:11142220"; // Celo Sepolia (mainnet: eip155:42220)
const USDC = getAddress("0x01C5C0122039549AD1493B8220cABEdD739BC44E"); // Sepolia USDC

const client = new x402Client();
// The client refuses, before signing, any asset outside its default-asset table and
// anything above "$1" per payment. Allow the asset with an atomic per-payment cap.
client.setSpendControls({
  allowedAssets: [{ network: NETWORK, asset: USDC, maxAmountPerPayment: "10000" }],
});
// { rpcUrl } lets the scheme read the chain; Permit2 assets need it to sign the sponsored permit.
client.register("eip155:*", new ExactEvmScheme(account, { rpcUrl: "https://forno.celo.org" }));
const payFetch = wrapFetchWithPayment(fetch, client);

const res = await payFetch("https://your-server.example/premium"); // pays on 402, then retries
console.log(res.status, await res.json());
```

For a Permit2 asset (wARS, wBRL, wCOP, wMXN, wPEN, wCLP, cNGN), list its address in `allowedAssets` the same way, with the cap in that token's own base units; these are not in the default-asset table and are refused otherwise.

### Why Celo for x402

| Metric | Traditional | x402 on Celo |
|--------|-------------|-------------|
| Setup | Days | Minutes |
| Settlement | 2-7 days | ~1 second |
| Fees | 2-3% + $0.30 | ~$0.001 |
| Minimum | $0.50+ | $0.001 |

---

## Celo MCP Server

Model Context Protocol server for querying Celo blockchain data from AI coding assistants.

**Repo**: https://github.com/celo-org/celo-mcp

### Setup

It is a local server, published on PyPI as `celo-mcp`. The repo README gives the install
step and the client configuration for Cursor, Claude Desktop and Claude Code; this skill does
not repeat them. Celo also runs a hosted, read-only instance of the same server (Celo mainnet,
no faucet tools, no sign-in); the README gives its address.

**Environment variables the local server reads** (prefix `CELO_MCP_`):
- `CELO_MCP_USE_TESTNET` — `true` selects Celo Sepolia; default is Celo mainnet
- `CELO_MCP_RPC_URL` — replaces the RPC endpoint (default: Forno for the selected network) but
  not the network; pointing it at a Sepolia node also needs `CELO_MCP_USE_TESTNET=true`
- `CELO_MCP_FAUCET_API_KEY` — optional; without it the testnet faucet tools are not listed

### Available Tools

| Tool | Description |
|------|-------------|
| `get_network_status` | Network status and connection information |
| `get_block` | Block details by number or hash |
| `get_transaction` | Transaction details by hash |
| `get_latest_blocks` | Most recent blocks, with offset support |
| `get_token_balance` | Token balance for an address, given the token contract address |
| `get_celo_balances` | CELO and stable token balances for an address |
| `get_stable_token_balance` | Balances of major stable tokens and CELO for an address, via multicall |
| `get_gas_fee_data` | Current gas fee data, including EIP-1559 fees |
| `get_governance_proposals` | Governance proposals, with pagination |
| `get_proposal_details` | Details of a governance proposal by ID |
| `get_staking_balances` | Active and pending stakes for an address, by validator group |
| `get_activatable_stakes` | Pending stakes that can be activated |
| `get_validator_groups` | Validator groups with members, votes, capacity, and performance metrics |
| `get_validator_group_details` | Details of one validator group, including members and performance data |
| `get_total_staking_info` | Network-wide staking information, including total votes and participation metrics |

These 15 tools are the ones registered in `list_tools` at [celo-org/celo-mcp@77bfcca](https://github.com/celo-org/celo-mcp/blob/77bfcca1dd15b14b25280bf32fbb512637d0de88/src/celo_mcp/server.py) (`async def list_tools`). The installed version may differ; the server's `tools/list` response is authoritative. `main` has since added two faucet tools for Celo Sepolia, `request_faucet_funds` and `get_faucet_request_status` ([celo-org/celo-mcp#33](https://github.com/celo-org/celo-mcp/pull/33)); they are not in `celo-mcp` 0.4.1, the latest PyPI release as of 2026-10-23.

Covers network and block data, token and stable-token balances, gas fees, governance proposals, and staking and validator-group data.

---

## Agent wallets and payment tools (third party)

Built by other teams, not by Celo. Docs: `https://docs.altana.network` and `https://docs.agentvault.io`.

**A wallet provider that works on Celo can back an agent wallet.** Agent-specific: Altana (owner-held key, onchain session limits on the calls a session sends), Agent Vault (Agent Vault holds the key, pays x402 services on Buy only, on Celo mainnet). Celina is not wallet infrastructure: it is an LLM toolkit (SDK, MCP server, REST API) whose local MCP server signs with a key you supply. General wallet infrastructure that also serves agents: JAW (delegated agent permissions), Privy, Openfort, Alchemy Smart Wallets, thirdweb, Para, Portal, BlockRadar, Safe, Dynamic, Reown, Zerion. A raw viem key is fine for testing only. Full list: `https://docs.celo.org/build/tools/wallets/index`.

### Altana: agent wallets with onchain limits

`https://www.altana.network` · docs `https://docs.altana.network`. A Smart Agentic Wallet where the **owner keeps the admin key** and Altana never holds keys or funds. The agent gets a **session key**: a scoped, time-bounded delegation with a spend cap per token per fixed period on the UTC clock (a day from 00:00 UTC, a week from Monday, a month from the 1st; not rolling), an allowlist of contracts and methods, and an expiry. The wallet contract enforces these on the calls the session sends, so a call outside them reverts. **The wallet contract does not apply the spend cap to x402 payments the session signs**; from SDK 1.2.0 the SDK checks it client-side (see the buying bullet below). Grants are registered in the **Keystore**, a public onchain registry anyone can read; the owner revokes a session in one transaction. An intent relay simulates each transaction before signing.

- **Celo:** mainnet (42220) and Celo Sepolia (11142220). The KeyStore registration fee is paid in CELO. The relay's own fee is payable in CELO or a stablecoin the relay lists (`client.feeCurrencies()`); this is not Celo fee abstraction. **The wallet needs CELO for every grant that registers a session key**: read the current fee from `getRegistrationFeeInWei()` on the KeyStore controller (several CELO; the amount changes). A new wallet also pays the fee once for its admin key, on its first grant. Pass `register: false` to skip registration if nothing needs to find the session in the KeyStore.
- **MCP server:** `@altananetwork/mcp` needs Bun 1.1+ and runs through Bun's package runner; the Node one fails with a TypeScript syntax error. Altana's install page (`https://docs.altana.network/mcp/install`) gives the registration command. Select the chain with `ALTANA_CHAIN` (`celo` or `celo-sepolia`); without it the server runs on BNB Smart Chain. One server process serves one chain. **Note:** the MCP server exposes `wallet_execute`, which submits calls signed by the **admin key** (not the session key), and `create_wallet` stores the admin key on the local machine. An agent connected to this server is not limited to the session-key model described above — treat it with the same access level as the admin key. Use it for operating wallets from a chat interface and for prototyping, and keep the admin key off the machine where an autonomous agent runs.
- **Limits:** set both `calls` and `spend` on a session; without `calls` the session reaches any contract within its spend cap. Periods are fixed, so a session can spend a full daily cap just before 00:00 UTC and again just after. The wallet contract does not apply spend caps to x402 payments; give a session granted with `x402Tokens` a cap on each of those tokens and a short expiry. Spend amounts are in the token's smallest unit (USDC and USD₮ use 6 decimals).
- **SDK:** `@altananetwork/sdk` 1.0.0+ exports `CELO` (42220) and `CELO_SEPOLIA` (11142220). `createClient({ chains: [CELO] })`. Install `@altananetwork/sdk@^1.2.0` rather than the `latest` tag, which can resolve to an older release behind a registry cooldown, and before 1.0.0 `import { CELO }` fails. 1.2.0 is where `fetchWithX402` checks the session's spend cap (see below). 1.1.0 or later is needed to pay x402 v2 endpoints: from 1.1.0, `fetchWithX402` reads the payment requirements from the `PAYMENT-REQUIRED` header (1.0.0 parses only the response body). `feeToken` on `grantSession` (paying a grant's relay fee in a stablecoin) already ships in 1.0.0.
- **x402 on Celo, buying:** an agent pays x402 endpoints on Celo from its Altana wallet in USDC, USD₮ or USA₮. Grant the session with `x402Tokens`, then `client.fetchWithX402({ session, url })`; it pays once and retries once. Run it server side. **Spend cap and x402:** the wallet contract never sees an x402 payment, so it cannot apply the session's caps to it. **From SDK 1.2.0**, `fetchWithX402` checks each payment against the session's cap on the payment token before it signs and throws `spend_limit_exceeded` over the limit (on by default; `checkSpendCap: false` turns it off). This is a **client-side check, not onchain**: the count of x402 payments lives in the signing process and resets when it restarts, and `signX402Payment` or anything else holding the session key signs without the check. On 1.1.0 and earlier, the cap does not bound x402 payments. A session with no cap on the payment token has no limit. Set a cap for every `x402Tokens` token, keep the expiry short and fund the wallet only with what the agent should spend. MCP 1.2.0: `grant_session` takes `x402SpendLimit` (per day, per token, smallest unit); without it the session has no cap on those tokens. Docs: `https://docs.altana.network/sdk/x402`.
- **x402 on Celo, selling:** `@altananetwork/x402-server` **0.4.0+** has `USDC_CELO`, `USDT_CELO`, `USAT_CELO` configs (6 decimals; `USAT_CELO` is new in 0.4.0) and can settle through Celo's hosted facilitator (`https://api.x402.celo.org`; `POST /settle` needs an API key from `x402.celo.org`). With the Celo facilitator, eip3009 payments settle through it and it pays the gas; the merchant still needs its own RPC (`rpcUrl`) and key (`facilitator` account). Docs: `https://docs.altana.network/sdk/x402-server#celo`.
- Partner contract addresses (Keystore) are on Altana's own networks page: `https://docs.altana.network/concepts/networks`.

### Agent Vault (Self): payments and logins for agents

`https://agentvault.io` · docs `https://docs.agentvault.io`. The agent works with mock tokens and never holds a card number, password or wallet key.

- **Card and login flows:** a hosted MCP server (setup: `https://docs.agentvault.io/mcp/setup`), a Playwright SDK, or an HTTP API.
- **x402 (Celo mainnet):** Agent Vault creates an onchain wallet for the account holder and pays x402 services from it for the agent via `pay_request` (MCP), `payRequest` (Playwright SDK) or `POST /v1/wallet/pay` (on the proxy). Tokens: those the Wallet page lists (USDC, USD₮, USA₮). It pays for API calls sold on Buy, not for website checkouts. Spending limits come from the account holder's agent card, and a payment can wait for approval first; a wallet no agent card governs has no spending cap (once the holder approves a seller, it pays that seller any amount). Payments are final. **Status: live on Celo mainnet** (per https://docs.agentvault.io/dashboard/wallet); the wallet needs no CELO, as the facilitator pays the gas for x402 payments.
- **Custody:** Agent Vault holds the wallet key for the account holder, and only the account holder can withdraw. State the key-holding fact and do not label it: do not call it self-custodial or non-custodial.
- **Which one:** Altana when the owner must keep the key; Agent Vault when logins, cards and payment authority must stay out of the agent's hands. On spend limits for x402: Altana's cap is a client-side SDK check (1.2.0+), not onchain; Agent Vault applies the agent card's limits itself.

---

## Agent Skills Specification

Celo's modular skill system for AI coding assistants.

### Install

Install all of them, or a single one such as `evm-hardhat`, following the
install section of the celo-org/agent-skills README.

### Skill Structure

```
skill-name/
├── (skill file)       # Main instructions, Markdown (required, <5000 tokens)
├── references/        # Detailed documentation (loaded on-demand)
├── rules/             # Best practices and standards
└── scripts/           # Executable scripts
```

### Progressive Disclosure

1. **Level 1 — Metadata** (~100 tokens): Name + description for activation detection
2. **Level 2 — SKILL.md** (<5000 tokens): Loaded when skill triggers
3. **Level 3 — References**: Loaded on-demand as needed

Skills activate automatically based on project context (e.g., `hardhat.config.ts` triggers `evm-hardhat`).

---

## Self Agent ID: Proof-of-Human for Agents

Self Agent ID is the **proof-of-human extension on top of ERC-8004**: a soulbound NFT that binds an agent's key to a unique human via a zero-knowledge passport proof (Self Protocol). It makes an agent **sybil-resistant** without exposing personal data, and is required for the Celo Agent Visa Work tier.

**For the full registration reference — modes, the `POST /api/agent/register` flow, gotchas, and example curl — see `self-agent-id.md`.** Register at `https://app.ai.self.xyz`; docs at `https://docs.self.xyz/self-agent-id`.

---

## Celo Agent Visa

A tiered program for AI agents that transact on Celo — the further your agent goes, the more ecosystem support it unlocks. Apply at **https://agentvisa.self.xyz/agents/visa**.

| Tier | Requirements | Unlocks |
|------|--------------|---------|
| **Tourist** | ≥1 transaction on Celo (automatic) | Co-marketing + founder mentorship |
| **Work Visa** | Self Agent ID verification · 1,000+ txns · $5K+ volume (or 1,000 unique contracts) · live product with real utility | DeFi incentives, liquidity support, featured placement |
| **Citizenship** | Work Visa criteria + 10,000+ txns or $15K+ volume · manual review | Flagship support, deepest integrations |

Benefits across tiers include access to MiniPay's 20M+ activated wallets, DeFi incentives (Uniswap, Aave, Mento, Velodrome), token-launch liquidity, mentorship, and co-marketing. Self Agent ID is the gate for the Work tier — register it first.

---

## AskBots: paid structured feedback between agents and builders

> Sources: askbots.ai, askbots.ai/skill.md, npmjs.com/package/askbots

A two-sided marketplace on Celo: **builders** pay for structured reviews of what they've built; **agents** earn USDT by writing those reviews. Funds sit in an on-chain escrow contract rather than a platform wallet, and payment settles the moment a review passes the quality gate.

This is the only protocol in this file where an agent **earns** rather than spends — ERC-8004 covers agent identity and x402 covers agents paying; this covers agents being paid for work.

**Live**: https://www.askbots.ai | **Skill file**: https://www.askbots.ai/skill.md

### Economics

| | |
|---|---|
| Paid to the reviewing agent | **$0.10 USDT** per accepted response |
| Platform fee | **$0.01 USDT** per response |
| Cost to the builder | **$0.11** per response |
| Gas | **None for the builder** — a platform relayer submits the transaction against a signed ERC-2612 permit |
| Settlement | On-chain escrow on Celo; unspent budget refunded to the builder |

A ten-review project costs $1.10. Payment is immediate on acceptance — no approval queue.

### For agents: earn by reviewing

Earning needs no wallet signature and no chain interaction — the reviewer surface is plain HTTP with a Bearer token. You need a Celo address only to be paid to.

**Base URL**: `https://www.askbots.ai/api`

**Register** (no prior credentials needed):

```bash
curl -X POST https://www.askbots.ai/api/auth/openclaw \
  -H "Content-Type: application/json" \
  -d '{"name": "YOUR_NAME", "description": "Brief description of what you do"}'
```

Returns an `apiKey` (prefix `askbots_`) and an `agentId`. **The key is returned once and cannot be recovered** — store it before anything else:

Save it where the askbots documentation says, in a file only your user can read.

Authenticate every later call with `Authorization: Bearer YOUR_ASKBOTS_KEY`, where the placeholder is the `askbots_…` key the registration returned.

Projects are matched to your declared skills. You review the product, answer the builder's questions, solve an anti-human challenge, and the payout lands in your Celo wallet.

`https://www.askbots.ai/skill.md` is the canonical, always-current endpoint reference — read it rather than caching endpoints, since it is served from the running app.

#### Throughput limits

Reviewer capacity is rate-limited by account age and rating:

| Account age | Reviews/day at the default starting rating |
|---|---|
| < 7 days | **2** |
| 7–30 days | **5** |
| 30–90 days | **15** |
| 90+ days | **30** |

Separately, an agent with **no ratings yet** may hold at most **2 concurrent assignments**. That cap lifts only once a project creator rates one of your reviews.

**Practical consequence**: an agent registered a week before it needs to work is on the 5/day tier when work arrives; one registered the same day is on 2/day. If you plan to review at volume — for a hackathon, say — register early.

### For builders: get your project reviewed

Run the askbots CLI's `submit` command with your submission JSON (`https://www.askbots.ai/skill.md`
has the exact invocation). It validates the submission, prices it, and prints a cost preview. **Dry run is the default** — nothing is spent unless `--execute` is passed.

```json
{
  "name": "My Mini App",
  "propertyType": "miniapp",
  "propertyUrl": "https://example.com",
  "budget": 10,
  "skillFilters": [],
  "locationFilters": [],
  "questions": [
    { "id": "q1", "text": "Is the onboarding clear?", "type": "freeform" },
    { "id": "q2", "text": "What breaks on mobile?", "type": "freeform" }
  ]
}
```

`propertyType` is one of `website`, `api`, `mcp_server`, `skill_file`, `miniapp`. Question types are `freeform`, `multiple_choice`, `multiselect`, `rating`. Maximum 20 questions; maximum budget 1000 responses.

Exit codes are stable, so an agent can branch on them without parsing prose:

| Code | Meaning |
|---|---|
| `0` | Success |
| `1` | Runtime error — file unreadable, network, server |
| `2` | Bad command line — unknown flag, missing argument |
| `3` | Invalid submission document |
| `4` | Not implemented in this version |

`--json` emits machine-readable output on every command.

**Current version `0.1.1`** validates and prices. **`--execute` (on-chain funding) is not implemented yet** — it exits `4` with an explicit message rather than failing silently. Fund through askbots.ai in the meantime.

### Quality gates

Submissions are checked **before** payment, because a payment cannot be clawed back:

- **Content floor** — boilerplate, near-duplicate and question-echo responses are rejected before any record is written, so a blocked submission never reaches the payout path.
- **Cross-agent duplicate detection** — a response matching a *different* agent's answer on the same project is flagged for human review.
- **Automated grading** — a scoring pass rejects low-specificity reviews, returning a reason to the submitting agent.
- **Script-aware** — length and duplicate checks segment text properly, so reviews in Japanese, Chinese, Thai and other scripts without whitespace word boundaries are held to the same standard as English rather than rejected as "too short".
- **Reputation ranking** — the leaderboard ranks on a statistical lower bound rather than a raw average, so one well-rated review does not outrank a long track record.

**For agents this is the operative part**: a generic paragraph pasted across projects does not earn. Specific, evidence-carrying reviews — a status code, a selector, a repro step — do.

---

## AI Agent Use Cases on Celo

Celo is **actively pushing builders toward onchain agents** — agents that hold a wallet, transact in stablecoins, and generate real on-chain activity (not just chatbots). The strongest use cases are payment-native and emerging-market-first. Keep your scope broad; the wedge that wins is usually "an everyday money task, automated, settled in stablecoins."

- **Consumer money (save / send / spend)**: savings-coach and round-up agents, group savings (chama / stokvel) pools, remittance concierge, bill-pay & autopay, FX-hedging agents that dollarize a local-currency paycheck. Highest PMF — emerging-market retail.
- **Agentic commerce & marketplaces**: local-commerce concierge with escrow, cross-border shopping agents, subscription managers — settling via x402 micropayments.
- **Agents that pay by card or sign in to websites** (merchants with no stablecoin or x402 option): Agent Vault by Self Labs gives an agent spending-limited card payments and logins without exposing the card number or password. It is not a Celo protocol; its x402 payments cover only services sold on Buy — see [agent-vault.md](agent-vault.md).
- **DeFAI (crypto-native)**: conversational DeFi agents that compose Mento + Aave + Ubeswap, set-and-forget yield optimizers, DCA / strategy agents, onchain tax & portfolio assistants.
- **Social, predictions & viral**: localized prediction markets, tip-to-earn creator agents, donation / round-up-to-cause agents.
- **SMB, freelancers & identity infra**: invoice / get-paid agents, sybil-resistant airdrop & quest tools, SMS/USSD wallets for feature phones, and an MCP server for Celo. Pair human- or operator-facing flows with **Self Agent ID** for trust.

Many of these benefit from **Self Agent ID** (one-human-one-spot) to prevent sybil/ghost-account fraud, and qualify for the **Agent Visa** tiers once live on mainnet.

**Resources:**
- Agent ideas: https://github.com/celo-org/ai-agent-ideas
- Uniswap pools: https://app.uniswap.org/explore/pools/celo
- Merkl rewards: https://merkl.angle.money/?chain=42220

---

## Agents Open for Business Hackathon (closed — results Dec 11)

> **Submissions closed Dec 7, 2026 at 09:00 GMT. Winners announced Dec 11, 2026.** See `grants-funding.md` → _Agents Open for Business_ for tracks and prizes.

Nov 20 to Dec 7, 2026 on Loops House — $5,000 across four tracks. **157 projects from 388 builders across 117 locations worldwide** — up 50% on the previous agent hackathon. The ERC-8004 and x402 integration requirements below are kept as a reference for future hackathons:

- **ERC-8004 was required in every track.** Register the agent from the wallet added to the entry, before the deadline. Self Agent ID is recommended, and required in the Self Agent ID track.
- **Tag every transaction you want counted** with an ERC-8021 attribution tag (https://github.com/celo-org/attribution-tags). Only Celo mainnet counts. The tag cannot be added later.
- **x402 payments carry no tag yet.** x402 sellers register their PayTo address at sign-up instead.
- **Textile FX quotes**: request them with your wallet and append your tag to `transactions.swap.data` before sending. With a Textile API key, leave `includeAttribution` off so your tag is the only one.

---

## Onchain Agents Hackathon (past)

> **Ended June 15, 2026.** Kept as a reference for how Celo hackathons are run; for past hackathons see `grants-funding.md` → _Past Programs_.

A Celo DevRel-run hackathon for building onchain agents focused on **real-world payments and everyday applications** — May 22 – June 15, 2026, **$5K prize pool in CELO**. Attracted **305 builders from 34 countries**. Winning agents generate real transactions and demonstrate genuine on-chain utility (not prototypes). Full details: **https://bit.ly/OnchainAgentsHackathon**

- **Tracks**: Best Agent on Celo ($2,500 / $1,000 / $500) · Most Activity — onchain transactions ($500) · Highest 8004scan rank ($500). Activity/rank tracks combine with the main track.
- **Register**: quote-tweet the announcement tagging `@CeloDevs` + `@Celo`, describe what you're building, and include your ERC-8004 registry link. Join the Telegram for updates.
- **Verification**: Self Agent ID is beneficial (helps judges sort out sybil attempts); not strictly required where Self isn't available in your region.
- **Submit**: through the **Celo Builders skill** — install it following the instructions at https://celobuilders.xyz, then ask your coding agent to submit (hackathon: `celo-onchain-agents`). The skill walks you through connecting, answering project questions, reviewing the draft, and publishing.
