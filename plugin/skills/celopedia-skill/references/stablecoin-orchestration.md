# Stablecoin Orchestration on Celo

> Source: apidocs.bridge.xyz, bridge.xyz
> Last updated: 2026-05-29

B2B APIs for moving money between fiat and stablecoins on Celo. This file covers Bridge, the
primary stablecoin orchestration platform supporting Celo today.

---

## Bridge

[Bridge](https://www.bridge.xyz/) is a stablecoin orchestration platform acquired by Stripe in
2024. It exposes APIs to move money between fiat and stablecoins programmatically, with KYC/KYB,
money transmission, and banking partnerships handled by Bridge.

### What's on offer

| Product | What it does | When to use |
| --- | --- | --- |
| Transfers | One-time fiat ↔ stablecoin or stablecoin ↔ stablecoin conversions | On-demand payments, payouts |
| Static template transfers | Reusable deposit instructions that auto-create new transfers when funds arrive | Recurring deposits from the same source |
| Virtual accounts | Real bank account numbers (ACH/Wire/SEPA/SPEI/Pix/Faster Payments) for your users; deposits auto-convert to stablecoins | Fiat on-ramps with local bank details |
| Liquidation addresses | Crypto address that auto-forwards and converts to a configured destination | Off-ramps, treasury sweeping |
| Wallets | Bridge-custodied stablecoin wallets per customer | Apps that don't want to handle key management |
| Cards | Visa virtual and physical cards backed by stablecoin balances (via Stripe Issuing) | Consumer card products, expense cards |
| Issuance | Launch a branded stablecoin or hold balances in USDB (yield-bearing) | Stablecoin issuers, treasury yield |

### Celo support

Celo is a supported chain across Bridge's APIs. Specify Celo using the `payment_rail` field on
transfer, virtual account, and liquidation address requests. Confirm the current
source/destination matrix via the
[Route Explorer](https://apidocs.bridge.xyz/get-started/introduction/what-we-support/payment-routes).

Stablecoins on Celo typically supported by Bridge:

* USDT
* USDC
* USDB (Bridge's native yield-bearing stablecoin)

Always verify the current route before integrating — sending an unsupported asset/chain pair to a
Bridge deposit address can result in permanent loss.

### Supported fiat rails

| Rail | Currency | Direction |
| --- | --- | --- |
| ACH | USD | In/out |
| Wire | USD | In/out |
| SEPA Instant, SEPA Credit | EUR | In/out |
| SPEI | MXN | In/out |
| Pix | BRL | In/out |
| Faster Payments | GBP | In/out |
| Bre-B, Bank Transfer PSE/ACH | COP | Beta |

### Critical caveats

* **EEA restriction**: USDT and Bridge-issued stablecoins (including USDB) are **not available to
  users in the EEA** due to MiCA-related restrictions. Use USDC for EU consumer flows.
* **Transaction minimums** are enforced per route. Check
  <https://apidocs.bridge.xyz/platform/orchestration/fees-and-mins/mins> before quoting.
* **Customer onboarding required**: every paying user must complete Bridge's KYC/KYB flow via a
  KYC link or hosted flow.
* **Idempotency keys** are required on most mutating endpoints. Generate a UUID per request.

### Minimal end-to-end flow (USD → USDT on Celo)

1. The developer's backend creates a hosted KYC link for the customer, and the customer completes it with Bridge.
2. The backend creates a USD virtual account for that customer with Celo USDT as the destination (payment rail
   `celo`, currency `usdt`, plus the customer's Celo address).
3. The customer gets the deposit instructions. When they wire USD in, Bridge converts it and sends USDT to the
   Celo address.

This handles customers' personal data and money, so it runs in the developer's own backend with their Bridge
account. Request formats: https://apidocs.bridge.xyz.

For the inverse direction (USDT on Celo → fiat), use the Transfers endpoint with an external
account as the destination.

### When Bridge is the right tool

* You need to issue fiat bank accounts to users in multiple countries
* You need to send fiat payouts at scale (payroll, supplier payments, creator payouts, remittances)
* You need to ship a card product backed by stablecoins

### When it isn't

* You only need a one-time consumer on-ramp — use a widget like Banxa, Transak, or MoonPay.
  Current provider lists: <https://docs.celo.org/learn/ramps> and
  <https://celo.org/ecosystem?category=Ramps> (coverage is per-country and changes often)
* You're moving funds between users entirely on-chain — use the Celo SDKs directly
* You're paying many recipients who already hold wallets — batch on-chain instead; see
  `bulk-payouts.md` (1,000 stablecoin payouts cost roughly $1.10 in network fees)
* You serve only EEA consumers and need USDT specifically — Bridge can't serve that route

### What the API covers

Hosted KYC links, fiat deposit accounts, payout bank accounts, transfers between fiat and stablecoins,
addresses that forward incoming crypto, and Bridge-custodied wallets.

### Authentication & sandbox

* Base URL (production): `https://api.bridge.xyz/v0/`
* Sandbox is available with separate API keys and a `simulate KYC approval` endpoint
* All requests require `Api-Key` header; mutating requests also require `Idempotency-Key`

### Webhooks

Bridge sends webhooks for transfer state changes, KYC status updates, virtual account activity,
and card events. Signature verification is supported via HMAC-SHA256. See
<https://apidocs.bridge.xyz/platform/additional-information/webhooks/overview>.

### Celo-specific integration tips

1. **Pair Bridge with fee abstraction.** If you're paying users in USDT on Celo, they can also
   *pay gas* in USDT via Celo's fee abstraction. The combination = a fully USD-denominated UX with
   no native gas friction. See `builder-guide.md` for fee abstraction patterns.
2. **Treasury yield.** Hold operational stablecoin reserves in USDB or sfrxUSD rather than USDT/USDC to earn
   automatic on-chain yield with no claim or stake step.

### Related skills and references

* On/off-ramps — <https://docs.celo.org/learn/ramps> and <https://celo.org/ecosystem?category=Ramps>
* `ecosystem.md` — broader Celo ecosystem directory: DEXes, bridges, wallets, infra
* `builder-guide.md` — Celo-specific dev patterns including fee abstraction

### Pricing

Bridge pricing depends on volume and product mix. See
<https://apidocs.bridge.xyz/platform/additional-information/pricing> or contact
sales@bridge.xyz for current rates. Developer fees can be added on top of Bridge fees and routed
to a developer-controlled external account.
