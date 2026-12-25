typeset -U path
path=("$HOME/.local/bin" $path)

HISTFILE="$XDG_STATE_HOME/zsh/history"
mkdir -p "${HISTFILE:h}" "${ZSH_COMPDUMP:h}"

setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_SAVE_NO_DUPS
setopt HIST_VERIFY
setopt INTERACTIVE_COMMENTS
setopt SHARE_HISTORY

alias reload_zsh='exec zsh'
alias lid-awake='sudo pmset -a disablesleep 1'
alias lid-sleep='sudo pmset -a disablesleep 0'

export HOMEBREW_BUNDLE_FILE="$XDG_CONFIG_HOME/Brewfile"

if [[ -z "$HOMEBREW_PREFIX" ]]; then
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
fi

autoload -Uz compinit
compinit -d "$ZSH_COMPDUMP"

if [[ -n "$commands[eza]" ]]; then
    alias ls="eza --grid --color auto --icons --sort=type"
    alias ll="eza --long --color always --icons --sort=type"
    alias la="eza --grid --all --color auto --icons --sort=type"
    alias lla="eza --long --all --color auto --icons --sort=type"
fi

if [[ -n "$commands[bat]" ]]; then
    alias cat=bat
fi

if [[ -n "$commands[nvim]" ]]; then
    export MANPAGER="nvim +Man!"
    alias vim=nvim
fi

if [[ -n "$commands[mise]" ]]; then
    if [[ "$TERM_PROGRAM" == "vscode" ]]; then
        eval "$(mise activate zsh --shims)"
    else
        eval "$(mise activate zsh)"
    fi
fi

if [[ -n "$commands[zoxide]" ]]; then
    export _ZO_DATA_DIR="$HOME/.local/share"
    export _ZO_ECHO=1
    alias cd=z
    eval "$(zoxide init zsh)"
fi

if [[ -n "$commands[starship]" ]]; then
    eval "$(starship init zsh)"
fi

if [[ -n "$commands[atuin]" ]]; then
    eval "$(atuin init zsh)"
fi

if [[ -n ${DOTFILES_PATH:-} ]]; then
    hash -d dotfiles="$DOTFILES_PATH"
fi

zshrc_local="${ZDOTDIR:-$HOME}/.zshrc.local"
if [[ -r "$zshrc_local" ]]; then
    source "$zshrc_local"
fi
unset zshrc_local

autosuggestions="$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
if [[ -r "$autosuggestions" ]]; then
    source "$autosuggestions"
    bindkey '^F' autosuggest-accept
fi
unset autosuggestions

syntax_highlighting="$HOMEBREW_PREFIX/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
if [[ -r "$syntax_highlighting" ]]; then
    source "$syntax_highlighting"
fi
unset syntax_highlighting
