#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/mock-bin" "$TMP/dist" "$TMP/install"
cp "$ROOT/target/release/rusty" "$TMP/dist/rusty-linux-x86_64"
tar -C "$TMP/dist" -czf "$TMP/rusty-linux-x86_64.tar.gz" rusty-linux-x86_64
(
  cd "$TMP"
  sha256sum rusty-linux-x86_64.tar.gz > SHA256SUMS-linux-x86_64
)
cat > "$TMP/mock-bin/curl" <<'CURL_MOCK'
#!/usr/bin/env bash
set -Eeuo pipefail
output=""
url=""
while (($#)); do
  case "$1" in
    --output) output=$2; shift 2 ;;
    *) url=$1; shift ;;
  esac
done
[[ -n "$output" && -n "$url" ]]
case "$url" in
  */rusty-linux-x86_64.tar.gz) cp "$RUSTY_FIXTURE_ARCHIVE" "$output" ;;
  */SHA256SUMS-linux-x86_64) cp "$RUSTY_FIXTURE_SUMS" "$output" ;;
  *) echo "Unexpected fixture URL: $url" >&2; exit 9 ;;
esac
CURL_MOCK
chmod +x "$TMP/mock-bin/curl"
export RUSTY_FIXTURE_ARCHIVE="$TMP/rusty-linux-x86_64.tar.gz"
export RUSTY_FIXTURE_SUMS="$TMP/SHA256SUMS-linux-x86_64"
PATH="$TMP/mock-bin:$PATH" sh "$ROOT/rusty-install.sh" --install-dir "$TMP/install"
"$TMP/install/rusty" version
PATH="$TMP/mock-bin:$PATH" sh "$ROOT/rusty-install.sh" --install-dir "$TMP/install"
[[ -x "$TMP/install/rusty.previous" ]]
sh "$ROOT/rusty-install.sh" --install-dir "$TMP/install" --rollback
"$TMP/install/rusty" version
PATH="$TMP/mock-bin:$PATH" sh "$ROOT/rusty-install.sh" --install-dir "$TMP/install"
sh "$ROOT/rusty-install.sh" --install-dir "$TMP/install" --uninstall
[[ ! -e "$TMP/install/rusty" && -x "$TMP/install/rusty.previous" ]]
echo "Rusty POSIX install/upgrade/rollback/uninstall tests passed"
