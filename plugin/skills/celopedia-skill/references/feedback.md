# Feedback & issue routing

Walks a user through reporting a bug or proposing a feature for the Celo
developer tools — without leaving their editor — and **routes** it to the
right repo. Default output is a drafted GitHub **issue**; for small fixes to
this skill's reference files and the Celo docs, it can be a drafted **change**
instead. The agent drafts; the user submits. Nothing is
filed with the user's account on their behalf: the hand-off is a prefilled
GitHub link the user opens and submits.

Use this when the user says things like "report a bug", "request a feature",
"something's wrong in the docs / this skill", "file an issue", or "give
feedback".

## 1. Route — pick the destination repo

Map the feedback to exactly one target using this table. If it's ambiguous,
ask the user to pick.

| Feedback is about | Target repo | Default action |
|---|---|---|
| The Celopedia skill itself (its content / reference files) | `celo-org/celopedia-skills` | Issue, or a proposed diff for a small reference-file fix |
| Celo docs (docs.celo.org) | `celo-org/docs` | Issue, or a proposed diff for a small doc fix |
| Celo Composer (scaffolding / templates) | `celo-org/celo-composer` | Issue |
| x402 SDK / attribution tags / ERC-8021 | `celo-org/attribution-tags` | Issue |
| x402 facilitator / gateway / payment infra | `celo-org/x402-facilitator` | Issue |

Routing hints:
- Wrong/outdated fact **in this skill's answer or reference files** →
  `celo-org/celopedia-skills`.
- Wrong/outdated content **on docs.celo.org** → `celo-org/docs`.
- Anything about Celo Composer (`@celo/celo-composer`), templates, or scaffolding →
  `celo-org/celo-composer`.
- x402: the SDK, `@celo/attribution-tags`, attribution/data-suffix, ERC-8021
  → `celo-org/attribution-tags`; the running facilitator, gateway, Docker
  image, or payment infra → `celo-org/x402-facilitator`. If unclear which of
  the two, ask.

## 2. Collect — fill the template

If the target repo publishes its own issue forms (they show on
`https://github.com/<target>/issues/new/choose`), mirror their fields.
Otherwise use the generic templates below — ask the user only for the fields that are still blank.

**Bug report**

```markdown
### What happened
<observed behavior>

### Expected
<what should have happened>

### Steps to reproduce
1. <step>
2. <step>

### Environment
<tool + version, OS, network (mainnet / Celo Sepolia), links>

### Additional context
<error text and references, with nothing private in them>
```

**Feature request**

```markdown
### Problem / motivation
<what's missing or painful today>

### Proposed solution
<what you'd like>

### Alternatives considered
<optional>

### Additional context
<optional>
```

## 3. Confirm — privacy gate (always)

Before handing anything off, show the user the drafted **title**, **body**, and the
**target repo**, and get explicit confirmation.

The draft must be public-safe. Strip anything private into neutral phrasing:
- No secrets: API keys, private keys, seed phrases, tokens or passwords.
- No wallet addresses, proprietary code or raw logs unless the user chooses to include them.
- No personal names ("a user reported" / "the partner team", not "X said").
- No references to private calls, meetings, transcripts, or internal reviews.
- No verbatim quotes from pasted source material.
- No private dates (public dates like a release are fine).

## 4. Hand off — issue (default)

Build a prefilled new-issue link (URL-encode title and body) and give it to the
user to open and submit themselves:

```
https://github.com/<target>/issues/new?title=<url-encoded-title>&body=<url-encoded-body>
```

The link carries the whole draft, so anything in it reaches GitHub when the user opens it.

Add `&labels=bug` or `&labels=enhancement` only if that label exists on the
repo. If the repo has issue forms, give the user the chooser link and the
drafted text to paste into the form:

```
https://github.com/<target>/issues/new/choose
```

A very long body can be too much for a browser link. In that case, give the
user the title and body as text with the plain `issues/new` link.

## 5. Hand off — change (small fixes only)

Only for `celo-org/celopedia-skills` (this skill's reference files) and
`celo-org/docs`, and only for small, unambiguous edits. Show the user the file,
the current text and the proposed text as a short diff. The user opens the pull
request from their own fork. For celopedia-skills, a reference-file change also
bumps `version` in the skill's front matter.

For anything ambiguous or high-stakes (a contract address, a chain param,
security-sensitive data) do **not** guess a fix. Draft an issue instead that
describes observed versus expected.

## Notes

- One piece of feedback → one destination. If a report spans two tools, draft
  the primary one and mention the other in the body.
- If a target link returns 404, the repo slug may have changed. Say so and
  point the user at `https://github.com/celo-org` to find the repo.
