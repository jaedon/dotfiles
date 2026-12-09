#!/usr/bin/env bash
# Install goshs into ~/.local/bin.
set -Eeuo pipefail

log() {
  printf '%s\n' "$*" >&2
}

trap 'log "goshs install failed (line ${LINENO})"' ERR

readonly GOSHS_BIN="$HOME/.local/bin/goshs"

main() {
  [[ -x "$GOSHS_BIN" ]] && exit 0

  mkdir -p "$(dirname "$GOSHS_BIN")"
  curl -sSfL https://goshs.de/install.sh | INSTALL_DIR="$HOME/.local/bin" sh
}

main "$@"
