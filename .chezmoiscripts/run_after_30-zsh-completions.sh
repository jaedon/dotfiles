#!/usr/bin/env bash
# Generate zsh completions for CLI tools into ~/.local/share/zsh/site-functions.
# Runs on every apply: generation is local and fast, and it follows "mise upgrade".
set -Eeuo pipefail

readonly MISE_BIN="$HOME/.local/bin/mise"
readonly COMP_DIR="$HOME/.local/share/zsh/site-functions"

log() {
  printf '%s\n' "$*" >&2
}

trap 'log "zsh completion setup failed (line ${LINENO})"' ERR

generate_completion() {
  local name=$1
  shift

  local tmp
  tmp="$(mktemp)"

  if "$@" >"$tmp" 2>/dev/null && grep -q '^#compdef' "$tmp"; then
    install -m 0644 "$tmp" "$COMP_DIR/$name"
  else
    log "skipped zsh completion: $name"
  fi

  rm -f "$tmp"
}

main() {
  # mise may be missing when an earlier step failed; do not add noise.
  [[ -x "$MISE_BIN" ]] || exit 0

  # Tools installed by mise are reachable through its shims.
  export PATH="$HOME/.local/share/mise/shims:$PATH"
  mkdir -p "$COMP_DIR"

  generate_completion _chezmoi chezmoi completion zsh
  generate_completion _codex codex completion zsh
  generate_completion _fd fd --gen-completions zsh
  generate_completion _gh gh completion -s zsh
  generate_completion _git-lfs git-lfs completion zsh
  generate_completion _mise "$MISE_BIN" completion zsh
  generate_completion _opencode opencode --completions zsh
  generate_completion _rclone rclone completion zsh -
  generate_completion _rex rex completion zsh
  generate_completion _rg rg --generate complete-zsh
  generate_completion _starship starship completions zsh
}

main "$@"
