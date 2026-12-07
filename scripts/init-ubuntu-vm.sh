#!/usr/bin/env bash
set -euo pipefail

# Target: Ubuntu 26.04 LTS+ (OrbStack VM)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_BIN="$HOME/.local/bin"

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; }

if
  [[ "$(uname -s)" != "Linux" ]] || ! command -v apt-get >/dev/null 2>&1
then
  err "This script is for Ubuntu/Debian Linux only."
  exit 1
fi

if [[ "$SCRIPT_DIR" != "$HOME/"* ]]; then
  err "Run this script from inside your Linux home directory ($HOME/dotfiles), not $SCRIPT_DIR."
  exit 1
fi

mkdir -p "$LOCAL_BIN"
export PATH="$LOCAL_BIN:$PATH"

install_apt_packages() {
  log "Updating apt and installing tools..."
  sudo apt-get update -y
  local apt_packages=(
    git gh curl zsh vim stow unzip jq ca-certificates gpg
    neovim fzf starship eza git-delta lazygit ripgrep zoxide fd-find bat
    build-essential clang clangd cmake pkg-config
    gdb strace
    lsof iproute2 tcpdump htop sysstat procps
    manpages-dev manpages-posix-dev
  )

  sudo apt-get install -y "${apt_packages[@]}"
  ln -sf "$(command -v fdfind)" "$LOCAL_BIN/fd"
  ln -sf "$(command -v batcat)" "$LOCAL_BIN/bat"
}

install_mise() {
  if command -v mise >/dev/null 2>&1; then
    log "mise already installed, skipping."
    return 0
  fi
  log "Installing mise..."
  sudo apt-get install -y extrepo
  sudo extrepo enable mise
  sudo apt-get update -y
  sudo apt-get install -y mise
}

setup_default_shell() {
  local zsh_path
  zsh_path="$(command -v zsh)"

  local current_shell
  current_shell="$(getent passwd "$USER" | cut -d: -f7)"
  if [[ "$current_shell" == "$zsh_path" ]]; then
    log "Default shell is already zsh."
    return 0
  fi

  log "Changing default shell to $zsh_path"
  sudo chsh -s "$zsh_path" "$USER"
}

main() {
  install_apt_packages
  install_mise

  local ubuntu_packages_for_stow=(
    git
    lazygit
    mise
    nvim
    starship
    vim
    zim
    zsh
  )
  GIT_CREDENTIAL_FALLBACK="cache --timeout=3600" \
    "$SCRIPT_DIR/setup-common.sh" "${ubuntu_packages_for_stow[@]}"

  setup_default_shell
  log "Ubuntu VM setup complete! Reconnect or run 'exec zsh' to start."
}

main
