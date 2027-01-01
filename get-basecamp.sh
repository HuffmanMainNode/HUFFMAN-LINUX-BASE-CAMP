#!/usr/bin/env bash
# Safe source bootstrap for Huffman Linux Base Camp.
set -Eeuo pipefail

REPO_URL="https://github.com/HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP.git"
ARCHIVE_URL="https://codeload.github.com/HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP/tar.gz/refs/heads/main"
DEST="${HOME}/HuffmanBaseCamp"
PROFILE="rookie"
UNPACK_ONLY=0
YES=0
SOURCE_DIR=""

usage() {
  cat <<'USAGE'
Huffman Linux Base Camp — source unpack and workstation setup

Usage:
  bash get-basecamp.sh [options]

Options:
  --destination PATH  Install source tree (default: ~/HuffmanBaseCamp)
  --profile NAME      rookie|developer|security|research|full (default: rookie)
  --unpack-only       Extract and verify source; do not install OS packages
  --yes               Pass confirmation through to the package installer
  --source-dir PATH   Copy a local source tree (testing/offline use)
  --help              Show this help

The source tree can be unpacked on Linux systems with Bash. Package profiles
currently support Ubuntu/Debian and apt only. No root access is needed to
unpack source; system packages require a separate, confirmed apt operation.
USAGE
}

while (($#)); do
  case "$1" in
    --destination) [[ $# -ge 2 ]] || { echo "--destination needs a path" >&2; exit 2; }; DEST=$2; shift 2 ;;
    --profile) [[ $# -ge 2 ]] || { echo "--profile needs a name" >&2; exit 2; }; PROFILE=$2; shift 2 ;;
    --unpack-only) UNPACK_ONLY=1; shift ;;
    --yes) YES=1; shift ;;
    --source-dir) [[ $# -ge 2 ]] || { echo "--source-dir needs a path" >&2; exit 2; }; SOURCE_DIR=$2; shift 2 ;;
    --help|-h) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

case "$PROFILE" in rookie|developer|security|research|full) ;; *) echo "Invalid profile: $PROFILE" >&2; exit 2 ;; esac
[[ "$(uname -s)" == Linux ]] || { echo "Base Camp source bootstrap currently targets Linux." >&2; exit 1; }

valid_tree() {
  local root=$1
  [[ -f "$root/README.md" && -f "$root/install.sh" && -f "$root/Cargo.toml" && -f "$root/manifests/profiles.json" && -d "$root/src" && -d "$root/tests" ]]
}

if [[ -n "$SOURCE_DIR" ]]; then
  SOURCE_DIR=$(cd "$SOURCE_DIR" && pwd)
  valid_tree "$SOURCE_DIR" || { echo "Local source tree is incomplete: $SOURCE_DIR" >&2; exit 1; }
  if [[ "$SOURCE_DIR" != "$DEST" ]]; then
    if [[ -e "$DEST" ]]; then
      if valid_tree "$DEST"; then
        SOURCE_DIR=$DEST
        echo "Base Camp source already exists at $DEST; refusing to overwrite it."
      else
        echo "Destination exists and is not a recognized Base Camp tree: $DEST" >&2; exit 1
      fi
    else
      mkdir -p "$(dirname "$DEST")"
      cp -a "$SOURCE_DIR" "$DEST"
      echo "Source tree copied to $DEST"
    fi
  fi
elif valid_tree "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; then
  SOURCE_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
  DEST=$SOURCE_DIR
  echo "Using the unpacked repository at $SOURCE_DIR"
elif valid_tree "$DEST"; then
  SOURCE_DIR=$DEST
  echo "Using existing Base Camp source at $DEST"
else
  command -v tar >/dev/null 2>&1 || { echo "tar is required to unpack Base Camp." >&2; exit 1; }
  TMP=$(mktemp -d "${TMPDIR:-/tmp}/huffman-basecamp.XXXXXX")
  cleanup() { rm -rf "$TMP"; }
  trap cleanup EXIT HUP INT TERM
  if [[ "${BASECAMP_FORCE_ARCHIVE:-0}" != 1 ]] && command -v git >/dev/null 2>&1; then
    echo "[1/4] Downloading Base Camp source with Git"
    git clone --depth 1 "$REPO_URL" "$TMP/source"
    SOURCE_DIR="$TMP/source"
  else
    if command -v curl >/dev/null 2>&1; then
      echo "[1/4] Downloading source archive over HTTPS"
      curl --fail --location --silent --show-error --proto '=https' --tlsv1.2 "$ARCHIVE_URL" --output "$TMP/source.tar.gz"
    elif command -v wget >/dev/null 2>&1; then
      echo "[1/4] Downloading source archive over HTTPS"
      wget --https-only -q "$ARCHIVE_URL" -O "$TMP/source.tar.gz"
    else
      echo "Install git, curl, or wget and retry." >&2; exit 1
    fi
    echo "[2/4] Checking archive paths"
    while IFS= read -r member; do
      case "$member" in
        /*|../*|*/../*|*/..|*\\*) echo "Unsafe archive path rejected: $member" >&2; exit 1 ;;
      esac
    done < <(tar -tzf "$TMP/source.tar.gz")
    mkdir "$TMP/source"
    tar --no-same-owner --no-same-permissions -xzf "$TMP/source.tar.gz" -C "$TMP/source" --strip-components=1
    SOURCE_DIR="$TMP/source"
  fi
  valid_tree "$SOURCE_DIR" || { echo "Downloaded archive is not a complete Base Camp source tree." >&2; exit 1; }
  if [[ -e "$DEST" ]]; then
    echo "Destination already exists: $DEST" >&2
    echo "Choose another --destination or move the existing directory; nothing was overwritten." >&2
    exit 1
  fi
  mkdir -p "$(dirname "$DEST")"
  mv "$SOURCE_DIR" "$DEST"
  SOURCE_DIR=$DEST
fi

valid_tree "$SOURCE_DIR" || { echo "Base Camp source validation failed." >&2; exit 1; }
echo "[3/4] Source tree verified"
echo "Location: $SOURCE_DIR"
echo "Profile:  $PROFILE"

if ((UNPACK_ONLY)); then
  echo "[4/4] Unpack complete. No system packages were installed."
  echo "Next: cd \"$SOURCE_DIR\" && bash install.sh --profile $PROFILE --dry-run"
  exit 0
fi

if [[ ! -f /etc/os-release ]]; then
  echo "Source is unpacked, but this system has no /etc/os-release; package setup skipped." >&2
  exit 0
fi
# shellcheck disable=SC1091
. /etc/os-release
if [[ "${ID:-}" != ubuntu && "${ID:-}" != debian && " ${ID_LIKE:-} " != *" debian "* ]]; then
  echo "Source is unpacked. Package profiles currently support Ubuntu/Debian only (detected ${ID:-unknown})." >&2
  echo "No system changes were made. See docs/INSTALLATION.md for the supported path." >&2
  exit 0
fi

INSTALL_ARGS=(--profile "$PROFILE")
((YES)) && INSTALL_ARGS+=(--yes)
echo "[4/4] Starting the existing package installer; it will show the package plan and request confirmation."
cd "$SOURCE_DIR"
bash ./install.sh "${INSTALL_ARGS[@]}"
