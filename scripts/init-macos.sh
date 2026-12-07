#!/usr/bin/env bash
set -euo pipefail

# Target: macOS (Apple Silicon & Intel)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BREWFILE="$DOTFILES_DIR/homebrew/.config/homebrew/Brewfile"

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  err "This script is for macOS only."
  exit 1
fi

load_homebrew() {
  local brew_bin
  for brew_bin in "/opt/homebrew/bin/brew" "/usr/local/bin/brew"; do
    if [[ -x "$brew_bin" ]]; then
      eval "$("$brew_bin" shellenv)"
      return 0
    fi
  done
  return 1
}

install_homebrew() {
  if load_homebrew; then
    log "Homebrew already installed, skipping."
    return 0
  fi

  log "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if ! load_homebrew; then
    err "Homebrew installation finished, but 'brew' binary was not found."
    exit 1
  fi
}

install_packages() {
  if [[ ! -f "$BREWFILE" ]]; then
    err "Brewfile not found at $BREWFILE"
    exit 1
  fi

  log "Installing packages from $BREWFILE"
  brew bundle --file="$BREWFILE"
}

main() {
  install_homebrew
  install_packages

  local macos_packages_for_stow=(
    ghostty
    git
    homebrew
    lazygit
    mise
    nvim
    starship
    superfile
    vim
    zellij
    zim
    zsh
  )
  local gcm_bin
  gcm_bin="$(command -v git-credential-manager || true)"
  if [[ -z "$gcm_bin" ]]; then
    warn "git-credential-manager not found, skipping fallback credential setup."
  fi
  GIT_CREDENTIAL_FALLBACK="$gcm_bin" \
    "$SCRIPT_DIR/setup-common.sh" "${macos_packages_for_stow[@]}"

  log "macOS setup complete! Reconnect or run 'exec zsh' to start."
}

main
