#!/usr/bin/env bash
# Pins the Phase 1 audit patterns in references/migrating-from-another-chain.md.
#
# The patterns are read out of the markdown, so the test checks what ships, not a
# copy. Phase 1 is a table (What to find | Regex | Scope); each row's regex runs with
# `rg` from inside fixture/, scoped as its Scope cell says, and its hit set
# (file:line) must equal expected/pN.txt exactly: every genuine hit found, every
# decoy left out.
#
# Run from anywhere:  tests/migration-audit/test.sh   (needs ripgrep: `rg`)
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
doc="$here/../../skills/celopedia-skill/references/migrating-from-another-chain.md"

command -v rg >/dev/null || { echo "ripgrep (rg) is required" >&2; exit 2; }

# Table rows under "## Phase 1": the Regex and Scope cells, tab-separated. A
# markdown table escapes a literal pipe as `\|`; cells are split on unescaped pipes
# only, then the escape is removed and the surrounding backticks dropped.
rows=()
while IFS= read -r line; do
  rows+=("$line")
done < <(
  awk '
    /^## Phase 1/ { in_phase = 1; next }
    in_phase && /^## / { exit }
    in_phase && /^\| What to find/ { in_table = 1; next }
    in_table && /^\|---/ { next }
    in_table && !/^\|/ { exit }   # first table only; Phase 1 has a token table too
    in_table && /^\|/ {
      # split on "|" not preceded by "\"
      n = 0; cell = ""; s = substr($0, 2)
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == "|" && substr(s, i - 1, 1) != "\\") { cells[++n] = cell; cell = "" }
        else cell = cell c
      }
      regex = cells[2]; scope = cells[3]
      gsub(/^[ \t]+|[ \t]+$/, "", regex); gsub(/^[ \t]+|[ \t]+$/, "", scope)
      gsub(/\\\|/, "|", regex)
      sub(/^`/, "", regex); sub(/`$/, "", regex)
      print regex "\t" scope
    }
  ' "$doc"
)

# The Scope cell is prose for the reader; this maps each wording to the rg arguments
# it means. An unknown wording fails the run, so a reworded scope cannot silently
# widen or narrow a pattern.
scope_args() {
  case "$1" in
    "everywhere") printf '%s' "" ;;
    "config and source files: ts, js, json, toml, sol, env, yaml, yml")
      printf '%s' "--type-add 'cfg:*.{ts,js,json,toml,sol,env,yaml,yml}' -tcfg" ;;
    "TypeScript and TSX") printf '%s' "-g '*.ts' -g '*.tsx'" ;;
    "Solidity") printf '%s' "-g '*.sol'" ;;
    "the Foundry and Hardhat config files") printf '%s' "foundry.toml hardhat.config.* 2>/dev/null" ;;
    *) echo "FAIL: unknown scope wording in Phase 1 table: '$1'" >&2; return 1 ;;
  esac
}

# Names in order: expected/pN.txt is the Nth row. A new or removed row changes the
# count and fails here until a fixture and an expected file are added for it.
names=(
  distinctive-chain-ids
  noisy-chain-ids
  rpc-and-explorer-hosts
  chain-object-imports
  native-gas-assumptions
  native-payout-idiom
  user-facing-eth
  toolchain-config
)

fail=0
if [ "${#rows[@]}" -ne "${#names[@]}" ]; then
  echo "FAIL: found ${#rows[@]} patterns in the Phase 1 table, test pins ${#names[@]}" >&2
  fail=1
fi

for i in "${!names[@]}"; do
  n=$((i + 1))
  name="${names[$i]}"
  row="${rows[$i]:-}"
  [ -n "$row" ] || continue
  regex="${row%%$'\t'*}"
  scope="${row#*$'\t'}"
  args="$(scope_args "$scope")" || { fail=1; continue; }
  # Single quotes inside the regex (the viem/chains row) would end the shell quote;
  # use a bash $'...' literal so the regex is passed to rg byte for byte.
  quoted="$(printf '%q' "$regex")"
  # rg exits 1 on no match; the diff below is the assertion, so tolerate it.
  # </dev/null: with no path argument and a pipe on stdin, rg searches stdin, not the
  # directory (caught when a CI-style pipe made a pattern hang).
  actual="$(cd "$here/fixture" && eval "rg -n $quoted $args" </dev/null | cut -d: -f1,2 | sort || true)"
  expected="$(sort "$here/expected/p$n.txt")"
  if [ "$actual" = "$expected" ]; then
    echo "ok   p$n $name ($(printf '%s\n' "$expected" | grep -c . || true) hits)"
  else
    echo "FAIL p$n $name" >&2
    diff <(printf '%s\n' "$expected") <(printf '%s\n' "$actual") | sed 's/^/     /' >&2 || true
    fail=1
  fi
done

exit "$fail"
