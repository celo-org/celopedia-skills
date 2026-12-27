# Agent Preflight Verification on Celo

> **Scope:** Build-time and runtime preflight checks for Celo ERC-8004 agents, Self Agent ID bindings, and x402 payment counterparties. Complements `agent-security.md` (application/renderer security) and `ai-agents.md` (ERC-8004 and x402 setup).

Autonomous agents on Celo Mainnet (Chain ID `42220`) often register mutable `https://` metadata URIs, ship placeholder endpoints, or transfer NFT ownership after an initial review. Before delegating tasks or signing an x402 stablecoin payment to an unfamiliar ERC-8004 agent, verify both the local repository hygiene (build time) and the counterparty's live on-chain state (runtime).

---

## 1. Build-Time Repository Checks

Before registering an ERC-8004 agent or publishing an agent skill package:

- **No sunset testnet configs:** Reject any references to Alfajores (chain ID `44787` or `alfajores-forno.celo-testnet.org`); target Celo Mainnet (`42220`) or Celo Sepolia (`11142220`).
- **Secret and `.env` hygiene:** Confirm `.env` files are gitignored and no private keys, mnemonics, or facilitator API keys appear in tracked files or prompt templates.
- **ERC-8004 manifest compliance:** Validate `type` (`https://eips.ethereum.org/EIPS/eip-8004#registration-v1`), `services` with `name` and `endpoint` fields, no placeholder hosts (`YOUR_USER/YOUR_REPO`, comma-joined domains, or `localhost`), and prefer content-addressed `ipfs://` or `data:` URIs over mutable `https://` URLs.
- **Canonical contract verification:** Cross-check hardcoded Celo Mainnet contract addresses against `contracts.md` and live bytecode (`eth_getCode`) rather than trusting unverified snippets.

---

## 2. Runtime Counterparty Verification (URI Drift & Ownership Checks)

A one-time off-chain audit goes stale as soon as an agent calls `setAgentURI` or transfers its ERC-8004 NFT. A safe runtime preflight check before paying an x402 endpoint verifies four live invariants on Celo Mainnet:

1. **Identity existence:** `ownerOf(agentId)` on the ERC-8004 Identity Registry (`0x8004A169FB4a3325136EB29fA0ceB6D2e539a432`) resolves to a non-zero owner.
2. **Zero URI drift:** `keccak256(tokenURI(agentId))` matches the expected or audited URI hash, ensuring metadata and service endpoints were not swapped after review.
3. **Zero unauthorized ownership transfer:** The current `ownerOf(agentId)` matches the owner recorded at audit time.
4. **Optional sybil-resistance signals:** Check live proof-of-human status against `SelfAgentRegistry` (`0xaC3DF9ABf80d0F5c020C06B04Cced27763355944`) and `Celo Agent Visa` (`0xCa97f7586CF9De62B8ca516d7Ee25f6AEae5e109`).

```typescript
import { createPublicClient, http, keccak256, toBytes } from "viem";
import { celo } from "viem/chains";

const IDENTITY_REGISTRY = "0x8004A169FB4a3325136EB29fA0ceB6D2e539a432" as const;

const identityAbi = [
  {
    name: "ownerOf",
    type: "function",
    stateMutability: "view",
    inputs: [{ name: "tokenId", type: "uint256" }],
    outputs: [{ type: "address" }],
  },
  {
    name: "tokenURI",
    type: "function",
    stateMutability: "view",
    inputs: [{ name: "tokenId", type: "uint256" }],
    outputs: [{ type: "string" }],
  },
] as const;

export async function checkAgentDrift(
  agentId: bigint,
  expectedOwner: `0x${string}`,
  expectedUriHash: `0x${string}`,
) {
  const client = createPublicClient({ chain: celo, transport: http("https://forno.celo.org") });
  const [owner, uri] = await Promise.all([
    client.readContract({ address: IDENTITY_REGISTRY, abi: identityAbi, functionName: "ownerOf", args: [agentId] }),
    client.readContract({ address: IDENTITY_REGISTRY, abi: identityAbi, functionName: "tokenURI", args: [agentId] }),
  ]);

  const uriHash = keccak256(toBytes(uri));
  return {
    ownerMatches: owner.toLowerCase() === expectedOwner.toLowerCase(),
    uriMatches: uriHash === expectedUriHash,
    owner,
    uriHash,
  };
}
```

---

## 3. Open-Source Community Tooling: Celo Preflight

`celo-preflight` (MIT, community tool by MeshFrontLab, not a core Celo protocol) packages the checks above into a zero-dependency Node.js CLI, MCP server, and non-custodial Celo Mainnet attestation contract:

- **Repository and setup docs:** https://github.com/MeshFrontLab/celo-preflight
- **Celo Mainnet `CeloPreflightRegistry`:** `0xBa5eA9218D11BA02Ea2Df7d1eD70e991843c252C` (Sourcify exact match: https://repo.sourcify.dev/42220/0xBa5eA9218D11BA02Ea2Df7d1eD70e991843c252C)
- **What it checks:**
  - Local repository audit (leaked secrets, `.env` parity, sunset Alfajores configs, prompt/skill safety, canonical Celo Mainnet bytecode).
  - Live ERC-8004 manifest inspection (decodes `https://`, `ipfs://`, `data:base64`, and `data:enc=gzip;base64` agent URIs).
  - On-chain `verifyCounterparty(agentId)` check that reads live `ownerOf()` and `tokenURI()` from ERC-8004 and live `balanceOf()` from `SelfAgentRegistry` and `Celo Agent Visa`, automatically invalidating stale attestations on URI drift or ownership transfer.

---

## Related

- `ai-agents.md`: ERC-8004 registries, metadata compliance, and hosted x402 facilitator
- `agent-security.md`: application-layer LLM and x402 spend security
- `self-agent-id.md`: Self Agent ID proof-of-human registration on Celo
- `contracts.md`: canonical Celo Mainnet and Sepolia contract addresses
