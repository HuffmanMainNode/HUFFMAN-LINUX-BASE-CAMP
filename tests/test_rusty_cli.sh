#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$ROOT"
cargo run --quiet --locked -- agent init "$TMP/agents/demo.toml"
cargo run --quiet --locked -- agent inspect "$TMP/agents/demo.toml"
cargo run --quiet --locked -- swarm init "$TMP/teams/demo.toml"
cargo run --quiet --locked -- swarm inspect "$TMP/teams/demo.toml"
cargo run --quiet --locked -- task init "$TMP/tasks/demo.toml"
cargo run --quiet --locked -- task inspect "$TMP/tasks/demo.toml"
if cargo run --quiet --locked -- agent init "$TMP/agents/demo.toml" >/dev/null 2>&1; then
  echo "Rusty overwrote an existing agent profile" >&2
  exit 1
fi
echo "Rusty CLI integration tests passed"
