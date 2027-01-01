#!/usr/bin/env bash
set -Eeuo pipefail
APP_NAME="Huffman Linux Base Camp"
PROFILE="rookie"
DRY_RUN=0
YES=0
usage() {
  cat <<'EOF'
Usage: bash install.sh [options]
  --profile NAME   rookie|developer|security|research|full (default: rookie)
  --dry-run        Show planned packages; make no changes
  --yes            Skip confirmation (not recommended)
  --help           Show this help
Ubuntu/Debian family only. Uses configured apt repositories; no third-party sources.
EOF
}
while (($#)); do
  case "$1" in
    --profile) [[ $# -ge 2 ]] || { echo "Missing profile name" >&2; exit 2; }; PROFILE="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --yes) YES=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done
case "$PROFILE" in rookie|developer|security|research|full) ;; *) echo "Invalid profile: $PROFILE" >&2; exit 2 ;; esac
[[ "$(uname -s)" == Linux ]] || { echo "Linux is required." >&2; exit 1; }
[[ -r /etc/os-release ]] || { echo "Cannot identify distribution." >&2; exit 1; }
# shellcheck disable=SC1091
. /etc/os-release
if [[ "${ID:-}" != ubuntu && "${ID:-}" != debian && " ${ID_LIKE:-} " != *" debian "* ]]; then
  echo "Ubuntu/Debian derivatives only; detected ${ID:-unknown}." >&2; exit 1
fi
command -v apt-get >/dev/null 2>&1 || { echo "apt-get is required." >&2; exit 1; }
declare -A PROFILE_PACKAGES
PROFILE_PACKAGES[rookie]="git python3 python3-venv python3-pip pipx build-essential curl ca-certificates"
PROFILE_PACKAGES[developer]="git python3 python3-venv python3-pip pipx build-essential cmake pkg-config jq ripgrep shellcheck cargo rustc rustfmt clang gdb binutils file strace ltrace podman buildah skopeo ansible-core"
PROFILE_PACKAGES[security]="git python3 python3-venv python3-pip jq shellcheck lynis apparmor-utils debsums gpg clamav binutils file strace tcpdump"
PROFILE_PACKAGES[research]="git python3 python3-venv python3-pip jq sqlite3 ripgrep poppler-utils tesseract-ocr libimage-exiftool-perl dnsutils whois"
PROFILE_PACKAGES[full]="git python3 python3-venv python3-pip pipx build-essential cmake pkg-config curl ca-certificates jq ripgrep shellcheck cargo rustc rustfmt clang gdb binutils file strace ltrace podman buildah skopeo ansible-core lynis apparmor-utils debsums gpg clamav tcpdump sqlite3 poppler-utils tesseract-ocr libimage-exiftool-perl dnsutils whois"
 # shellcheck disable=SC2206
read -r -a REQUESTED <<< "${PROFILE_PACKAGES[$PROFILE]}"
AVAILABLE=(); MISSING=()
for package in "${REQUESTED[@]}"; do
  if apt-cache show "$package" >/dev/null 2>&1; then AVAILABLE+=("$package"); else MISSING+=("$package"); fi
done
echo "$APP_NAME — profile: $PROFILE — ${PRETTY_NAME:-$ID}"
printf 'Available: %s\n' "${AVAILABLE[*]:-(none)}"
(("${#MISSING[@]}" == 0)) || printf 'Unavailable: %s\n' "${MISSING[*]}"
echo "No external repositories, remote scripts, agents, telemetry, or network listeners are configured."
echo "Review optional tools and their privileges before using them; installation does not authorize testing targets."
if ((DRY_RUN)); then echo "Dry run complete; no changes made."; exit 0; fi
(("${#AVAILABLE[@]}" > 0)) || { echo "No packages available." >&2; exit 1; }
if (( ! YES )); then
  read -r -p "Install the listed packages using apt? [y/N] " answer
  case "$answer" in [yY]|[yY][eE][sS]) ;; *) echo "Cancelled."; exit 0 ;; esac
fi
if ((EUID == 0)); then APT=(apt-get); else
  command -v sudo >/dev/null 2>&1 || { echo "sudo required for installation." >&2; exit 1; }
  APT=(sudo apt-get)
fi
"${APT[@]}" update
"${APT[@]}" install --no-install-recommends -y "${AVAILABLE[@]}"
echo "Base packages installed. Review documentation and configure tools individually."
if [[ "$PROFILE" == developer || "$PROFILE" == full ]]; then
  if command -v cargo >/dev/null 2>&1; then
    cargo install --path . --locked --root "$HOME/.local"
    echo "Rusty installed under $HOME/.local/bin; add that directory to PATH if needed."
  else
    echo "Rust toolchain unavailable; Rusty was not installed." >&2
  fi
fi
echo "This does not constitute a complete or certified security workstation."
