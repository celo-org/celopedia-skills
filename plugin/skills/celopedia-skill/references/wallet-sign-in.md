# Wallet Sign-In on Celo (SIWE, Supabase Auth)

> **Source of truth:** https://docs.celo.org/build/sign-in-with-celo-wallet (code, SQL, error table).
> Last updated: 2026-12-14.

Load for "sign in with wallet", "SIWE", "wallet auth", "Supabase web3 login".

**MiniPay Mini App → no message signing.** Mini Apps must not ask users to sign to
authenticate (MiniPay docs). Use the account connected on load; see `minipay-common-mistakes.md` §2.

**Web app → SIWE:**

| Need | Use |
|---|---|
| Supabase, EOA wallets | `signInWithWeb3({ chain: "ethereum", options: { signInWithEthereum: { chainId: 42220 } } })`, supabase-js 2.58.0+ |
| Smart wallets (ERC-1271/6492) or no Supabase | viem `verifySiweMessage` on `celo`, your own session |

## Supabase gotchas

- Accepts any chain ID and keys the user on the address, so it does not enforce Celo. The
  latest sign-in's chain lands as `"42220"` in `user_metadata` and `auth.identities`.
- Never gate RLS on `user_metadata`: users rewrite it with `updateUser`. Read
  `auth.identities` in a `security definer` function (docs page, _Accept only Celo_).
- No nonce: a captured signature replays for the 10-minute window.
- Turn on CAPTCHA and the Web3 rate limit; sign-ups are free to automate.
- `Wallet method eth_requestAccounts is missing or invalid` also means the user rejected
  or a request is pending (MetaMask `-32002`): don't say "unsupported wallet".

## Custom verifier checklist (viem)

- Nonce from `generateSiweNonce()`, server-side or in a signed httpOnly cookie; delete it on
  the first successful verify.
- Domain and URI from fixed values, never the request `Host`.
- `parseSiweMessage`, then require `chainId === 42220`, the expected `uri` and an
  `expirationTime`: `verifySiweMessage` checks none of them unless the message has them.
- Pass `address` to `verifySiweMessage`; it checks it only when passed.
