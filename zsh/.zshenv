# Prevent Ubuntu/Debian /etc/zsh/zshrc from calling compinit before Zim
skip_global_compinit=1

# Fall back to xterm-256color if the host lacks terminfo for $TERM (e.g. Ghostty on a fresh Linux VM)
if [[ -n "${TERM:-}" ]] && (( $+commands[infocmp] )) && ! infocmp "$TERM" >/dev/null 2>&1; then
  export TERM="xterm-256color"
fi

# Rust / Cargo environment (if installed)
if [[ -f "$HOME/.cargo/env" ]]; then
  source "$HOME/.cargo/env"
fi
