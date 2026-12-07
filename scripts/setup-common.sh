#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; }

for bin_dir in "$HOME/.local/bin" "/opt/homebrew/bin" "/usr/local/bin"; do
  if [[ -d "$bin_dir" && ":$PATH:" != *":$bin_dir:"* ]]; then
    export PATH="$bin_dir:$PATH"
  fi
done

if [[ $# -eq 0 ]]; then
  err "Usage: $0 <package> [package ...]"
  exit 1
fi
PACKAGES=("$@")

stow_packages() {
  if ! command -v stow >/dev/null 2>&1; then
    err "stow is not installed."
    exit 1
  fi

  mkdir -p "$XDG_CONFIG_HOME" "$HOME/.local/bin"

  log "Stowing from $DOTFILES_DIR: ${PACKAGES[*]}"
  local fold_pkgs=("nvim")
  local pkg
  for pkg in "${PACKAGES[@]}"; do
    if [[ " ${fold_pkgs[*]} " == *" $pkg "* ]]; then
      stow -R -d "$DOTFILES_DIR" -t "$HOME" "$pkg"
    else
      stow -R --no-folding -d "$DOTFILES_DIR" -t "$HOME" "$pkg"
    fi
  done
}

has_pkg() {
  local target="$1"
  local pkg
  for pkg in "${PACKAGES[@]}"; do
    [[ "$pkg" == "$target" ]] && return 0
  done
  return 1
}

setup_gitconfig_local() {
  has_pkg "git" || return 0

  local local_cfg="$HOME/.gitconfig"
  if [[ ! -f "$local_cfg" ]]; then
    cp "$SCRIPT_DIR/templates/gitconfig.template" "$local_cfg"
    warn "Created $local_cfg - remember to fill in [user] name/email"
    return 0
  fi

  if ! git config --file "$local_cfg" user.name >/dev/null 2>&1; then
    warn "$local_cfg exists, remember to fill in [user] name/email"
  else
    log "$local_cfg already configured, skipping."
  fi
}

setup_git_credential() {
  has_pkg "git" || return 0

  local local_cfg="$HOME/.gitconfig"

  # 1. Fallback for non-GitHub HTTPS remotes (must come before per-URL rules)
  if [[ -n "${GIT_CREDENTIAL_FALLBACK:-}" ]]; then
    if ! git config --file "$local_cfg" --get-all credential.helper >/dev/null 2>&1; then
      log "Configuring fallback Git credential helper in $local_cfg"
      git config --file "$local_cfg" --add credential.helper ""
      git config --file "$local_cfg" --add credential.helper "$GIT_CREDENTIAL_FALLBACK"
    fi
  fi

  # 2. GitHub / Gist handled by gh CLI
  if command -v gh >/dev/null 2>&1; then
    local host
    for host in "https://github.com" "https://gist.github.com"; do
      if ! git config --file "$local_cfg" --get-all "credential.${host}.helper" >/dev/null 2>&1; then
        log "Configuring gh credential helper for $host in $local_cfg"
        git config --file "$local_cfg" --add "credential.${host}.helper" ""
        git config --file "$local_cfg" --add "credential.${host}.helper" "!gh auth git-credential"
      fi
    done
  fi
}

setup_mise() {
  has_pkg "mise" || return 0

  if ! command -v mise >/dev/null 2>&1; then
    warn "mise is not installed yet, skipping 'mise install'."
    return 0
  fi

  local mise_cfg="$XDG_CONFIG_HOME/mise/config.toml"
  if [[ ! -f "$mise_cfg" ]]; then
    warn "$mise_cfg not found, skipping 'mise install'."
    return 0
  fi

  log "Installing toolchains via mise"
  mise trust "$mise_cfg"
  mise install
}

main() {
  stow_packages
  setup_gitconfig_local
  setup_git_credential
  setup_mise
  log "Done! Open a new shell (or run 'exec zsh') to apply changes."
}

main
