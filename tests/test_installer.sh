#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for profile in rookie developer security research full; do
  output="$(bash "$ROOT/install.sh" --profile "$profile" --dry-run)"
  grep -q "Dry run complete" <<<"$output"
done
if bash "$ROOT/install.sh" --profile invalid --dry-run >/dev/null 2>&1; then
  echo "invalid profile unexpectedly accepted" >&2; exit 1
fi
if bash "$ROOT/install.sh" --unknown >/dev/null 2>&1; then
  echo "unknown option unexpectedly accepted" >&2; exit 1
fi
echo "installer tests passed"
