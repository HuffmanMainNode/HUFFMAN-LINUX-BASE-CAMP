#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

bash -n "$ROOT/get-basecamp.sh"
bash "$ROOT/get-basecamp.sh" --help >/dev/null
bash "$ROOT/get-basecamp.sh" --source-dir "$ROOT" --destination "$TMP/HuffmanBaseCamp" --unpack-only >"$TMP/first.log"
grep -q 'Source tree copied' "$TMP/first.log"
for required in README.md install.sh Cargo.toml manifests/profiles.json src/main.rs tests/test_rusty_cli.sh; do
  [[ -f "$TMP/HuffmanBaseCamp/$required" ]] || { echo "missing unpacked file: $required" >&2; exit 1; }
done
bash "$TMP/HuffmanBaseCamp/install.sh" --profile rookie --dry-run >/dev/null
if bash "$ROOT/get-basecamp.sh" --profile invalid --unpack-only >/dev/null 2>&1; then
  echo "invalid profile unexpectedly accepted" >&2; exit 1
fi
if bash "$ROOT/get-basecamp.sh" --unknown >/dev/null 2>&1; then
  echo "unknown option unexpectedly accepted" >&2; exit 1
fi
if bash "$ROOT/get-basecamp.sh" --source-dir "$ROOT" --destination "$TMP/HuffmanBaseCamp" --unpack-only >"$TMP/second.log"; then
  grep -q 'already exists' "$TMP/second.log"
else
  echo "repeat unpack failed" >&2; exit 1
fi
echo "Base Camp bootstrap tests passed"
