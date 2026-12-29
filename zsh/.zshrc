export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME=""

plugins=( 
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# ============================================================================
# WAYLAND DISPLAY SELF-HEAL
# ============================================================================
# A shared tmux server can hand a pane a stale, empty WAYLAND_DISPLAY (ours is
# first spawned by the XWayland wezterm dropdown, which blanks it). With it
# empty, wl-paste can't reach the clipboard, so image paste in Claude Code
# silently does nothing. If it's unset/empty but a live Wayland socket exists,
# point it at that socket. Keys off the socket, not the OS, so it works on Sway
# and on GNOME/Ubuntu Wayland; on plain X11 there is no socket, so it does
# nothing. The (N) glob qualifier yields nothing (no error) when none match.
if [ -z "$WAYLAND_DISPLAY" ]; then
    _wl_runtime="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    for _sock in "$_wl_runtime"/wayland-[0-9](N); do
        [ -S "$_sock" ] && export WAYLAND_DISPLAY="${_sock##*/}" && break
    done
    unset _wl_runtime _sock
fi

# Set-up icons for files/directories in terminal using lsd
if command -v lsd &>/dev/null; then
    alias ls='lsd'
    alias la='ls -a'
    alias lla='ls -la'
    alias lt='ls --tree'
fi

# ============================================================================
# NEOVIM CONFIGURATIONS
# ============================================================================
# LazyVim is the default nvim config
alias l='nvim'
alias lh='nvim .'
alias db='nvim +DBUI'
# Minimal/custom Neovim config (for experimentation)
alias n='NVIM_APPNAME="nvim-custom" ~/.local/opt/nvim-0.13/bin/nvim'

# Default editor (used by Claude Code Ctrl+G, git, etc.)
export EDITOR='nvim'
export VISUAL='nvim'
export LESS='-FRX'

# ============================================================================
# UTILITY ALIASES
# ============================================================================
# Typing practice
alias t="ttyper"
alias quest='python3 ~/Documents/notes/game-dev/terminal-quest/quest.py'
alias place='python3 ~/Documents/notes/game-dev/terminal-place/place.py'

alias o="opencode"
alias c="claude"
alias cl="clear"

function y {
    local cwd_file="$(mktemp -t yazi-cwd.XXXXXX)" cwd
    command yazi "$@" --cwd-file="$cwd_file"
    cwd="$(<"$cwd_file")"
    rm -f -- "$cwd_file"
    [ -d "$cwd" ] && cd -- "$cwd"
}

# Inside tmux, kew can take kitty for WezTerm, and then the album picture is broken.
kew() {
    if [[ "$(tmux display -p '#{client_termname}' 2>/dev/null)" == xterm-kitty ]]; then
        env -u WEZTERM_EXECUTABLE -u WEZTERM_PANE KITTY_PID=1 kew "$@"
    else
        command kew "$@"
    fi
}

# Color support for grep
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# ============================================================================
# NVM (Node Version Manager)
# ============================================================================
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" --no-use
node_bin=("$NVM_DIR"/versions/node/v$(<"$NVM_DIR/alias/default")*/bin(Nn[-1]))
[ -n "$node_bin" ] && export PATH="$node_bin:$PATH"
unset node_bin
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# ============================================================================
# API KEYS & CLOUD CONFIGURATION
# ============================================================================
# Load secrets from ~/.secrets.zsh (not tracked in git)
[ -f ~/.secrets.zsh ] && source ~/.secrets.zsh

# ============================================================================
# PATH MODIFICATIONS
# ============================================================================
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"

# ============================================================================
# SHELL ENHANCEMENTS
# ============================================================================
# Starship prompt
eval "$(starship init zsh)"
# Zoxide (better cd command)
eval "$(zoxide init zsh)"
export FZF_DEFAULT_OPTS="--color=base16,bg+:0,gutter:-1"
command -v fzf >/dev/null && source <(fzf --zsh 2>/dev/null)
# Rust environment
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
# System cargo (pacman) has no .cargo/env, so add the install bin dir ourselves.
[ -d "$HOME/.cargo/bin" ] && case ":$PATH:" in *":$HOME/.cargo/bin:"*) ;; *) export PATH="$HOME/.cargo/bin:$PATH" ;; esac

# ============================================================================
# KEY BINDINGS
# ============================================================================
# Ctrl+Backspace to delete whole word backward
bindkey '^H' backward-kill-word
# Ctrl+Delete to delete whole word forward
bindkey '^[[3;5~' kill-word


# Android builds (Shoty mobile)
export JAVA_HOME="$HOME/.jdks/jdk-17.0.20.1+1"
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
