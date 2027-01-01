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
Ubuntu/Debian family only. No third-party repositories or remote scripts.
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
PROFILE_PACKAGES[developer]="git python3 python3-venv python3-pip pipx build-essential cmake pkg-config jq ripgrep shellcheck"
PROFILE_PACKAGES[security]="git python3 python3-venv python3-pip jq shellcheck"
PROFILE_PACKAGES[research]="git python3 python3-venv python3-pip jq sqlite3 ripgrep"
PROFILE_PACKAGES[full]="git python3 python3-venv python3-pip pipx build-essential cmake pkg-config curl ca-certificates jq ripgrep shellcheck sqlite3"
read -r -a REQUESTED <<< "${PROFILE_PACKAGES[$PROFILE]}"
AVAILABLE=(); MISSING=()
for package in "${REQUESTED[@]}"; do
  if apt-cache show "$package" >/dev/null 2>&1; then AVAILABLE+=("$package"); else MISSING+=("$package"); fi
done
echo "$APP_NAME — profile: $PROFILE — ${PRETTY_NAME:-$ID}"
printf 'Available: %s\n' "${AVAILABLE[*]:-(none)}"
(("${#MISSING[@]}" == 0)) || printf 'Unavailable: %s\n' "${MISSING[*]}"
echo "No external repositories, remote scripts, services, agents, telemetry, or listeners are configured."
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
echo "Base packages installed. This does not constitute a complete or certified security workstation."
