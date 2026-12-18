# Self Agent ID

> Source: https://docs.self.xyz/docs/agent-id/overview/ The API behind it can change; Self's docs have the current shape.

Self Agent ID is Self Protocol's **proof-of-human extension on top of ERC-8004**. It binds an AI agent's keypair to a real human via a zero-knowledge passport proof and mints a **soulbound ERC-721 NFT on Celo**. This is the Sybil-resistance layer some programs require (e.g. the Onchain Agents hackathon's *Verification* criterion).

| | ERC-8004 Identity Registry | Self Agent ID |
|---|---|---|
| What | Mints an agent NFT (open to anyone) | Adds a proof-of-human binding |
| Trust | None inherent | Soulbound NFT ↔ human nullifier via ZK passport |
| See | `ai-agents.md` | this file |

## Prerequisites

- **Self mobile app** with a scanned identity document. Mainnet (chain `42220`) needs a **real passport**; Celo Sepolia testnet (`11142220`) accepts mock documents in the app.
- The wallet you want as the agent identity / human owner. To link a Self Agent ID to an ERC-8004 agent, reuse the **same wallet** so the human owner matches.

## Flow

Registration is the human owner's task: it needs their passport and their phone. Self offers an SDK, a CLI and an API for it: https://docs.self.xyz/docs/agent-id/overview/ (Celo page: https://docs.celo.org/build/agents/self-agent-id). What happens:

1. The owner starts a registration session and gets a QR code or a deep link.
2. The owner scans their passport in the Self app. The ZK proof is generated on-device; only a proof and a nullifier go on-chain.
3. The session status becomes `registered` and the soulbound NFT exists on Celo.
4. In the linked and wallet-free modes Self generates the agent key, and the owner collects it and stores it.

### Registration modes

| Mode | `humanAddress` required? | Agent key |
|---|---|---|
| `linked` | yes | server-generated (exportable) |
| `wallet-free` | no | server-generated (exportable) |
| `ed25519` | no | bring-your-own Ed25519 (sign a challenge first) |
| `ed25519-linked` | yes | bring-your-own Ed25519 |
| `privy` / `smartwallet` | yes | provider-managed |

In the `ed25519` modes the owner signs a challenge with their existing key first.

## ⚠️ Gotchas

- **Status auth (for developers integrating the API):** the status endpoint takes the session token as a bearer header; passing it as a query param returns `400` despite what the OpenAPI spec says.
- **Session TTL:** registration sessions expire in ~30 min. Expiry returns `410` but does **not** undo an on-chain registration that already completed — verify on-chain (or via a fresh session) rather than re-scanning.
- **`linked` creates a new agent key** bound to your `humanAddress`; it is *not* your wallet's key. If you need your existing key to be the agent, use an `ed25519` mode.

## Related
- `ai-agents.md` — ERC-8004 identity + reputation registries
