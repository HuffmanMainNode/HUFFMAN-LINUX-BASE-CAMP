#!/bin/sh
set -eu
REPO="HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP"
INSTALL_DIR="${HOME}/.local/bin"
ACTION=install
while [ "$#" -gt 0 ]; do
  case "$1" in
    --install-dir) [ "$#" -ge 2 ] || { echo "--install-dir requires a path" >&2; exit 2; }; INSTALL_DIR=$2; shift 2 ;;
    --rollback) ACTION=rollback; shift ;;
    --uninstall) ACTION=uninstall; shift ;;
    --help|-h) echo "Usage: sh rusty-install.sh [--install-dir PATH] [--rollback|--uninstall]"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
BIN="$INSTALL_DIR/rusty"; PREVIOUS="$INSTALL_DIR/rusty.previous"
if [ "$ACTION" = rollback ]; then
  [ -x "$PREVIOUS" ] || { echo "No previous Rusty binary exists." >&2; exit 1; }
  [ ! -e "$BIN" ] || mv "$BIN" "$BIN.failed"
  mv "$PREVIOUS" "$BIN"; echo "Rollback complete: $BIN"; exit 0
fi
if [ "$ACTION" = uninstall ]; then rm -f "$BIN"; echo "Removed $BIN"; exit 0; fi
OS=$(uname -s); ARCH=$(uname -m)
case "$OS:$ARCH" in
  Linux:x86_64|Linux:amd64) PLATFORM=linux-x86_64; ARCHIVE=rusty-linux-x86_64.tar.gz; MEMBER=rusty-linux-x86_64 ;;
  Darwin:arm64|Darwin:aarch64) PLATFORM=macos-aarch64; ARCHIVE=rusty-macos-aarch64.tar.gz; MEMBER=rusty-macos-aarch64 ;;
  *) echo "Unsupported platform: $OS/$ARCH. No changes made." >&2; exit 1 ;;
esac
command -v tar >/dev/null 2>&1 || { echo "tar is required." >&2; exit 1; }
if command -v curl >/dev/null 2>&1; then
  download() { curl --fail --location --silent --show-error --proto '=https' --tlsv1.2 "$1" --output "$2"; }
elif command -v wget >/dev/null 2>&1; then
  download() { wget --https-only -q "$1" -O "$2"; }
else echo "Install curl or wget, then retry." >&2; exit 1; fi
if command -v sha256sum >/dev/null 2>&1; then hash_file() { sha256sum "$1" | awk '{print tolower($1)}'; }
elif command -v shasum >/dev/null 2>&1; then hash_file() { shasum -a 256 "$1" | awk '{print tolower($1)}'; }
else echo "sha256sum or shasum is required." >&2; exit 1; fi
BASE_URL="https://github.com/$REPO/releases/latest/download"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/rusty-install.XXXXXX")
cleanup() { rm -rf "$TMP"; }; trap cleanup EXIT HUP INT TERM
echo "[1/6] Detecting platform: $PLATFORM"
echo "[2/6] Downloading release archive and checksum manifest"
download "$BASE_URL/$ARCHIVE" "$TMP/$ARCHIVE"
download "$BASE_URL/SHA256SUMS-$PLATFORM" "$TMP/SHA256SUMS"
EXPECTED=$(awk -v name="$ARCHIVE" '$2 == name || $2 == "*" name {print tolower($1)}' "$TMP/SHA256SUMS")
[ -n "$EXPECTED" ] || { echo "Checksum manifest missing $ARCHIVE." >&2; exit 1; }
ACTUAL=$(hash_file "$TMP/$ARCHIVE")
[ "$EXPECTED" = "$ACTUAL" ] || { echo "Checksum mismatch. Refusing install." >&2; exit 1; }
echo "[3/6] SHA-256 verified"
CONTENTS=$(tar -tzf "$TMP/$ARCHIVE")
[ "$CONTENTS" = "$MEMBER" ] || { echo "Unexpected archive contents." >&2; exit 1; }
mkdir "$TMP/unpacked"; echo "[4/6] Unpacking verified binary"
tar -xzf "$TMP/$ARCHIVE" -C "$TMP/unpacked" "$MEMBER"
[ -f "$TMP/unpacked/$MEMBER" ] || { echo "Executable missing after extraction." >&2; exit 1; }
chmod 755 "$TMP/unpacked/$MEMBER"; mkdir -p "$INSTALL_DIR"
if [ -e "$BIN" ]; then cp "$BIN" "$PREVIOUS.new"; chmod 755 "$PREVIOUS.new"; mv "$PREVIOUS.new" "$PREVIOUS"; fi
mv "$TMP/unpacked/$MEMBER" "$BIN.new"; chmod 755 "$BIN.new"; mv "$BIN.new" "$BIN"
echo "[5/6] Installed to $BIN"; "$BIN" version
echo "[6/6] Complete. Roll back with: sh rusty-install.sh --rollback"
case ":$PATH:" in *":$INSTALL_DIR:"*) ;; *) echo "Add $INSTALL_DIR to PATH: export PATH=\"$INSTALL_DIR:\$PATH\"" ;; esac
