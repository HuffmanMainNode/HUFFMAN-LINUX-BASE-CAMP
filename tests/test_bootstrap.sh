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

# Exercise the archive fallback without depending on network access.
mkdir -p "$TMP/mock-bin" "$TMP/standalone"
cp "$ROOT/get-basecamp.sh" "$TMP/standalone/get-basecamp.sh"
cat >"$TMP/mock-bin/curl" <<'CURL_MOCK'
#!/usr/bin/env bash
set -Eeuo pipefail
output=""
while (($#)); do
  if [[ "$1" == --output ]]; then output=$2; shift 2; else shift; fi
done
[[ -n "$output" ]]
cp "$BASECAMP_TEST_ARCHIVE" "$output"
CURL_MOCK
chmod +x "$TMP/mock-bin/curl"
tar -czf "$TMP/source.tar.gz" --exclude=.git -C "$(dirname "$ROOT")" "$(basename "$ROOT")"
PATH="$TMP/mock-bin:$PATH" BASECAMP_FORCE_ARCHIVE=1 BASECAMP_TEST_ARCHIVE="$TMP/source.tar.gz" \
  bash "$TMP/standalone/get-basecamp.sh" --destination "$TMP/ArchiveInstall" --unpack-only >"$TMP/archive.log"
grep -q 'Unpack complete' "$TMP/archive.log"
[[ -f "$TMP/ArchiveInstall/README.md" && -f "$TMP/ArchiveInstall/src/main.rs" ]]

# A traversal member must be rejected before extraction.
python3 - "$TMP/unsafe.tar.gz" <<'PY_ARCHIVE'
import io, sys, tarfile
with tarfile.open(sys.argv[1], "w:gz") as archive:
    payload = b"must-not-be-extracted"
    item = tarfile.TarInfo("../escape")
    item.size = len(payload)
    archive.addfile(item, io.BytesIO(payload))
PY_ARCHIVE
if PATH="$TMP/mock-bin:$PATH" BASECAMP_FORCE_ARCHIVE=1 BASECAMP_TEST_ARCHIVE="$TMP/unsafe.tar.gz" \
  bash "$TMP/standalone/get-basecamp.sh" --destination "$TMP/UnsafeInstall" --unpack-only >/dev/null 2>&1; then
  echo "unsafe archive unexpectedly accepted" >&2; exit 1
fi
[[ ! -e "$TMP/escape" && ! -e "$TMP/UnsafeInstall" ]]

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
