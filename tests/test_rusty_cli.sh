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

cp "$TMP/tasks/demo.toml" "$TMP/tasks/unsafe-network.toml"
sed -i 's/network = false/network = true/' "$TMP/tasks/unsafe-network.toml"
if cargo run --quiet --locked -- task inspect "$TMP/tasks/unsafe-network.toml" >/dev/null 2>&1; then
  echo "Rusty accepted network access in a default-deny task" >&2
  exit 1
fi

cp "$TMP/tasks/demo.toml" "$TMP/tasks/unknown-field.toml"
printf '\nunknown_field = "not-allowed"\n' >> "$TMP/tasks/unknown-field.toml"
if cargo run --quiet --locked -- task inspect "$TMP/tasks/unknown-field.toml" >/dev/null 2>&1; then
  echo "Rusty accepted an unknown task field" >&2
  exit 1
fi

cp "$TMP/tasks/demo.toml" "$TMP/tasks/path-traversal.toml"
sed -i 's|./workspace|../outside|g' "$TMP/tasks/path-traversal.toml"
if cargo run --quiet --locked -- task inspect "$TMP/tasks/path-traversal.toml" >/dev/null 2>&1; then
  echo "Rusty accepted a path outside the declared workspace" >&2
  exit 1
fi

ln -s "$TMP/tasks/demo.toml" "$TMP/tasks/symlink.toml"
if cargo run --quiet --locked -- task inspect "$TMP/tasks/symlink.toml" >/dev/null 2>&1; then
  echo "Rusty accepted a symlink configuration" >&2
  exit 1
fi

if cargo run --quiet --locked -- agent init "$TMP/agents/demo.toml" >/dev/null 2>&1; then
  echo "Rusty overwrote an existing agent profile" >&2
  exit 1
fi

echo "Rusty CLI integration tests passed"
