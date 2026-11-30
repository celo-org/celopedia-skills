# ERC-8004 Validation Registry (preview)

> Source: `ValidationRegistryUpgradeable.sol` in github.com/erc-8004/erc-8004-contracts at `b9e466c`, and the ABI in that repo's `abis/ValidationRegistry.json`. Every function, event and revert string below was checked against the deployed Celo Mainnet implementation (selectors and topics in its bytecode; reverts by `eth_call` simulation) and the read examples were run on Celo Mainnet and Celo Sepolia.
> Last updated: 2026-11-30. The validation part of the spec is still being revised; re-check the contracts repo before quoting.

## Deployments (preview)

| Network | Validation Registry | Points at Identity Registry |
|---|---|---|
| Celo Mainnet | `0x8004Cc8439f36fd5F9F049D9fF86523Df6dAAB58` | `0x8004A169FB4a3325136EB29fA0ceB6D2e539a432` |
| Celo Sepolia | `0x8004Cb1BF31DAf7788923b405b754f57acEB4272` | `0x8004A818BFB912233c491871b3d84c89A494BD9e` |

These are the CREATE2 vanity addresses in the contracts repo's `scripts/addresses.ts` at `b9e466c`, the same addresses on every chain it deploys to. The README doesn't list them yet because the Validation section of the spec is still being revised. On both networks, `getIdentityRegistry()` returns the Identity Registry above and `getVersion()` returns `2.0.0`.

**Upgradeable, single-key owner.** Each address is an ERC-1967 proxy. On both networks the implementation is `0xdb31f5d9167f8ebc8b30fbbf814c4d297c2d7f99` and `owner()` is `0x547289319C3e6aedB179C0b8e8aF0B5ACd062603`, an externally owned account that also owns the Identity Registry. That key can swap the implementation at any time, so treat this as a preview: pin the implementation you tested against and re-check it before relying on a result (see _Verify the deployment first_).

---

## What it is

The Identity Registry says *who* an agent is and the Reputation Registry collects *opinions* about it. The Validation Registry records *checks*: an agent's owner asks a named validator to verify a piece of work, and the validator posts a 0–100 result on-chain. A validator can be anything that signs a transaction: a service that re-runs the work, a staked re-executor, a zkML verifier, a TEE oracle. The registry judges nothing; it records who asked whom and what they answered.

## Interface

| Function | Who may call | Notes |
|---|---|---|
| `validationRequest(address validatorAddress, uint256 agentId, string requestURI, bytes32 requestHash)` | the agent's owner or an approved operator | Reverts `"bad validator"` for the zero address, `"exists"` if `requestHash` was used before (by anyone), `"Not authorized"` for any other caller |
| `validationResponse(bytes32 requestHash, uint8 response, string responseURI, bytes32 responseHash, string tag)` | only the validator named in the request | Reverts `"not validator"` for anyone else and `"resp>100"` above 100. Can be called again: the latest answer overwrites the earlier one and updates `lastUpdate` |
| `getValidationStatus(bytes32 requestHash)` | anyone | Returns `(validatorAddress, agentId, response, responseHash, tag, lastUpdate)`. Reverts `"unknown"` for a hash that was never requested |
| `getSummary(uint256 agentId, address[] validatorAddresses, string tag)` | anyone | Returns `(uint64 count, uint8 avgResponse)` over **answered** requests only; integer average; `""` = all tags; `[]` = all validators |
| `getAgentValidations(uint256 agentId)` | anyone | Every `requestHash` for an agent |
| `getValidatorRequests(address validatorAddress)` | anyone | Every `requestHash` sent to a validator |
| `getIdentityRegistry()` / `getVersion()` | anyone | The Identity Registry this deployment checks ownership against; the contract version (`2.0.0` on Celo today) |

Events: `ValidationRequest(address indexed validatorAddress, uint256 indexed agentId, string requestURI, bytes32 indexed requestHash)` and `ValidationResponse(address indexed validatorAddress, uint256 indexed agentId, bytes32 indexed requestHash, uint8 response, string responseURI, bytes32 responseHash, string tag)`.

`requestHash` should be `keccak256` of the exact bytes behind `requestURI` (the job to check), so the validator and anyone else can confirm they are looking at the same request. `responseHash` does the same for the validator's evidence behind `responseURI`.

## Verify the deployment first

Asking a contract which Identity Registry it uses only proves what that contract says: any contract can return the right address and `"2.0.0"`. So anchor the check on the known address first, then confirm the implementation behind the proxy is the one you tested against, and only then read its configuration:

```typescript
import { createPublicClient, http, getAddress, parseAbi } from 'viem';
import { celo } from 'viem/chains';

export const validationRegistryAbi = parseAbi([
  'function validationRequest(address validatorAddress, uint256 agentId, string requestURI, bytes32 requestHash)',
  'function validationResponse(bytes32 requestHash, uint8 response, string responseURI, bytes32 responseHash, string tag)',
  'function getValidationStatus(bytes32 requestHash) view returns (address validatorAddress, uint256 agentId, uint8 response, bytes32 responseHash, string tag, uint256 lastUpdate)',
  'function getSummary(uint256 agentId, address[] validatorAddresses, string tag) view returns (uint64 count, uint8 avgResponse)',
  'function getAgentValidations(uint256 agentId) view returns (bytes32[])',
  'function getIdentityRegistry() view returns (address)',
  'function getVersion() view returns (string)',
]);

// Celo Mainnet values from the Deployments table above.
const VALIDATION_REGISTRY = '0x8004Cc8439f36fd5F9F049D9fF86523Df6dAAB58';
const IDENTITY_REGISTRY = '0x8004A169FB4a3325136EB29fA0ceB6D2e539a432';
const EXPECTED_IMPLEMENTATION = '0xdb31f5d9167f8ebc8b30fbbf814c4d297c2d7f99'; // the version you tested against
const ERC1967_IMPLEMENTATION_SLOT = '0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc';
const publicClient = createPublicClient({ chain: celo, transport: http('https://forno.celo.org') });

export async function verifyValidationRegistry(address: `0x${string}`) {
  if (getAddress(address) !== getAddress(VALIDATION_REGISTRY)) {
    throw new Error(`${address} is not the published Validation Registry ${VALIDATION_REGISTRY}`);
  }
  const slot = await publicClient.getStorageAt({ address, slot: ERC1967_IMPLEMENTATION_SLOT });
  const implementation = slot ? getAddress(`0x${slot.slice(-40)}`) : undefined;
  if (implementation !== getAddress(EXPECTED_IMPLEMENTATION)) {
    throw new Error(`implementation is ${implementation}, expected ${EXPECTED_IMPLEMENTATION}: re-review before trusting results`);
  }
  const identity = await publicClient.readContract({ address, abi: validationRegistryAbi, functionName: 'getIdentityRegistry' });
  if (getAddress(identity) !== getAddress(IDENTITY_REGISTRY)) {
    throw new Error(`points at identity registry ${identity}, expected ${IDENTITY_REGISTRY}`);
  }
  return publicClient.readContract({ address, abi: validationRegistryAbi, functionName: 'getVersion' });
}
```

On Celo Sepolia use `celoSepolia`, `https://forno.celo-sepolia.celo-testnet.org` and the Sepolia addresses from the Deployments table. The implementation is the same on both networks.

## Request a validation (agent owner)

```typescript
import { keccak256, toBytes } from 'viem';

// 1. Publish the job somewhere the validator can read (https://, ipfs:// or a data: URI).
const job = JSON.stringify({
  agentId: '42',
  nonce: crypto.randomUUID(), // makes requestHash unique; does NOT stop a front-run (see Pitfalls)
  claim: { txHash: '0x...', minAmount: '10000' },
});
const requestURI = `data:application/json;base64,${Buffer.from(job).toString('base64')}`;
const requestHash = keccak256(toBytes(job));

// 2. Ask a validator. Sent by the agent's owner or an approved operator (walletClient with that account).
await walletClient.writeContract({
  address: VALIDATION_REGISTRY, // verified with verifyValidationRegistry()
  abi: validationRegistryAbi,
  functionName: 'validationRequest',
  args: [VALIDATOR_ADDRESS, 42n, requestURI, requestHash],
});

// 3. After it is mined, confirm the request on-chain is yours (see Pitfalls: requestHash can be taken first).
const [onchainValidator, onchainAgentId] = await publicClient.readContract({
  address: VALIDATION_REGISTRY, abi: validationRegistryAbi, functionName: 'getValidationStatus', args: [requestHash],
});
if (onchainAgentId !== 42n || getAddress(onchainValidator) !== getAddress(VALIDATOR_ADDRESS)) {
  throw new Error('requestHash was registered by someone else: publish a new job and request again');
}
```

Which job format a validator accepts is up to that validator: read its documentation, for example the `services` in its own ERC-8004 registration file.

## Read results (anyone)

```typescript
// One request: who answered, what, and when.
const [validator, agentId, response, responseHash, tag, lastUpdate] = await publicClient.readContract({
  address: VALIDATION_REGISTRY, abi: validationRegistryAbi, functionName: 'getValidationStatus', args: [requestHash],
});

// Track record with the validators you trust, for one tag ('' = all tags).
const [count, avgResponse] = await publicClient.readContract({
  address: VALIDATION_REGISTRY, abi: validationRegistryAbi, functionName: 'getSummary', args: [42n, [VALIDATOR_ADDRESS], ''],
});
```

## Pitfalls

- **Pass the validators you trust** to `getSummary`. With `[]`, every validator counts. Nothing stops an owner naming its own address, or a second wallet it controls, as the validator and answering 100.
- **`getSummary` has no time window.** For freshness, check `lastUpdate` on the specific request.
- **Answers can be overwritten** by the same validator; re-read before acting on an old result.
- **Unanswered vs. failed:** the contract keeps a `hasResponse` flag but `getValidationStatus` doesn't return it, and `lastUpdate` is already set when the request is made. An unanswered request reads as `response = 0`, `responseHash = 0x0…0`. Treat a non-zero `responseHash` as "answered" only if the validator documents that it always posts one; otherwise look for its `ValidationResponse` event.
- **`requestHash` is global, first-come, and not bound to the sender.** A second request with the same hash reverts `"exists"`, even from another agent. The hash sits in your transaction's calldata, so anyone who sees it before it is mined can register it first under their own agent and validator. A nonce in the job does not prevent that. Your request then reverts, and `getValidationStatus` reports their agent and validator. Defend on the read side: after mining, check that `agentId` and `validatorAddress` match what you sent (step 3 above). As a validator, check that the `agentId` inside the job equals the on-chain `agentId` before answering. Readers should do the same, not trust a `requestHash` on its own.
- **`getSummary` loops over every request for the agent.** An owner can add requests without limit, until the call goes over an RPC's `eth_call` gas cap and reverts. For an agent with many requests, read `getAgentValidations` and the `ValidationResponse` events instead.
- **The implementation can change** (see _Deployments_). A result read after an upgrade comes from different code than the one documented here: re-run `verifyValidationRegistry` before acting on one.
- **The owner chooses what to submit.** A high average shows the submitted claims checked out, not that every claim the agent made was checked.

## Related
- `ai-agents.md` — ERC-8004 registries, Contract Deployments, Metadata Compliance
- `self-agent-id.md` — proof-of-human on top of ERC-8004
- `agent-security.md` — permanent on-chain reputation and what an agent should never sign
