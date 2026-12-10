# ============================================================================
# zshrc
# ============================================================================

# ============================================================================
# Oh My Zsh (install with omz-bootstrap)
# ============================================================================
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""                                                # prompt is starship
plugins=(git sudo zsh-256color zsh-autosuggestions zsh-syntax-highlighting)
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
HISTFILE="$ZDOTDIR/.zsh_history"                            # omz defaults to ~/.zsh_history
[[ -r $ZSH/oh-my-zsh.sh ]] && source "$ZSH/oh-my-zsh.sh"    # must precede bindkey/aliases below

export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/starship.toml"
command -v starship &>/dev/null && eval "$(starship init zsh)"

setopt INTERACTIVE_COMMENTS

# ============================================================================
# Editor Configuration
# ============================================================================
export EDITOR=nvim

# ============================================================================
# Shell Behavior
# ============================================================================
# Vim keybindings
bindkey -v

# Lower key timeout for faster mode switching
KEYTIMEOUT=1

# Uncomment to prevent searching for commands not found in package manager
# unset -f command_not_found_handler

# ============================================================================
# Plugin Integrations
# ============================================================================

# Zoxide (better cd)
# Regenerate cache if missing or older than the binary
zoxide_cache="$HOME/.cache/zsh/zoxide.zsh"
if [[ ! -f "$zoxide_cache" || "$(command -v zoxide)" -nt "$zoxide_cache" ]]; then
  mkdir -p "$(dirname "$zoxide_cache")"
  zoxide init zsh > "$zoxide_cache"
fi
source "$zoxide_cache"

# fzf integration
fzf_cache="$HOME/.cache/zsh/fzf.zsh"
if [[ ! -f "$fzf_cache" || "$(command -v fzf)" -nt "$fzf_cache" ]]; then
  mkdir -p "$(dirname "$fzf_cache")"
  fzf --zsh > "$fzf_cache"
fi
source "$fzf_cache"

export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
# walker-skip only affects fzf's built-in walker (ALT-C); fd already respects .gitignore
export FZF_DEFAULT_OPTS="--layout=reverse --bind 'ctrl-a:first,ctrl-e:last'
  --walker-skip .git,node_modules,target,.cache
  --bind 'ctrl-y:execute-silent(wl-copy -- {})+abort'"

# Ctrl+T
export FZF_CTRL_T_COMMAND="fd --hidden --follow --exclude .git"
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always {}'"

# Alt+C
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=auto {}'"

# Ctrl+R
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:hidden:wrap --bind '?:toggle-preview'"

# ** completion
_fzf_compgen_path() {
  fd --hidden --follow --exclude .git . "$1"
}
_fzf_compgen_dir() {
  fd --type d --hidden --follow --exclude .git . "$1"
}

# Interactive yay using fzf
alias iyay="yay -Slq | fzf --multi --preview 'yay -Si {1}' | xargs -ro yay -S"

# fzf git add
gaf() (
    root=$(git rev-parse --show-toplevel) || return
    builtin cd -q "$root" || return  # paths below are root-relative; subshell keeps caller's cwd
    # unstaged modified/deleted + untracked
    git ls-files -z --modified --others --exclude-standard --deduplicate |
        fzf --multi --read0 --print0 --exit-0 \
            --preview 'git ls-files --error-unmatch -- {} >/dev/null 2>&1 \
                         && git diff --color=always -- {} \
                         || git diff --no-index --color=always -- /dev/null {}' |
        xargs -0 -r git add --
)

# ============================================================================
# File & Directory Aliases
# ============================================================================
# Basic commands
alias cat='bat'                                             # better cat with syntax highlighting
alias vim='nvim'                                            # use neovim

# Directory listing (eza)
alias l='eza -1 --icons=auto'                               # short list
alias ls='eza -lh --icons=auto --sort=name --group-directories-first' # long list
alias la='eza -lha --icons=auto --sort=name --group-directories-first' # long list all
alias lt='eza --icons=auto --tree'                          # list folder as tree

# Directory navigation
alias cd='z'                                                # use zoxide instead of cd
alias ..='cd ..'
alias ...='cd ../..'
alias .3='cd ../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'

# Safety aliases
alias rm='rm -I'                                            # don't do anything stupid

# Set brightness
setbrightness() {
    local brightness=$1
    if [[ $brightness -gt 100 ]]; then
        brightness=100
    elif [[ $brightness -lt 1 ]]; then
        brightness=1
    fi
    ddcutil --terse setvcp 10 $brightness > /dev/null 2>&1
}

# ============================================================================
# Application Aliases
# ============================================================================
# Open apps detached
vlc() { command vlc "$@" &>/dev/null & disown; }
mpv() { command mpv "$@" &>/dev/null & disown; }
zathura() { command zathura "$@" &>/dev/null & disown; }
libreoffice() { command libreoffice "$@" &>/dev/null & disown; }
loupe() { command loupe "$@" &>/dev/null & disown; }
darktable() { command darktable "$@" &>/dev/null & disown; }
okular() { command okular "$@" &>/dev/null & disown; }
xournalpp() { command xournalpp "$@" &>/dev/null & disown; }

# Betterbird
alias betterbird='GDK_BACKEND=x11 betterbird'

# ============================================================================
# Clipboard Management
# ============================================================================
alias ccb='wl-copy --clear && wl-copy --clear --primary'    # clear clipboard

# ============================================================================
# SSH Agent
# ============================================================================
# Start ssh agent automatically
if [[ ! -S "$SSH_AUTH_SOCK" ]]; then
  if ! pgrep -u "$USER" ssh-agent > /dev/null; then
    ssh-agent -t 1h > "$XDG_RUNTIME_DIR/ssh-agent.env"
  fi
  source "$XDG_RUNTIME_DIR/ssh-agent.env" >/dev/null
fi

export PATH="$HOME/.local/bin/verse:$PATH"

# Node NVM lazy load
export NVM_DIR="$HOME/.nvm"

nvm() {
  unfunction nvm
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
  nvm "$@"
}
