# XDG Base Directory
export XDG_CONFIG_HOME="$HOME/.config"

# Set up Homebrew on macOS
if [[ -f "/opt/homebrew/bin/brew" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f "/usr/local/bin/brew" ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# Added by OrbStack: command-line tools and integration
# Comment this line if you don't want it to be added again.
if [[ -f ~/.orbstack/shell/init.zsh ]]; then
  source ~/.orbstack/shell/init.zsh 2>/dev/null || :
fi

# User-local binaries
typeset -U PATH path
if [[ -d "$HOME/.local/bin" ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi

# mise shims for non-interactive shells and GUI apps
if (( $+commands[mise] )); then
  eval "$(mise activate zsh --shims)"
fi
