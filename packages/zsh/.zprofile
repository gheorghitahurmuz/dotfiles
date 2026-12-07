typeset -U path

if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

path=("$HOME/.local/bin" $path)

if [[ -n ${DOTFILES_PATH:-} ]]; then
    path=("$DOTFILES_PATH/bin" $path)
fi

if [[ -n "$commands[mise]" ]]; then
    eval "$(mise activate zsh --shims)"
fi

zprofile_local="${ZDOTDIR:-$HOME}/.zprofile.local"
if [[ -r "$zprofile_local" ]]; then
    source "$zprofile_local"
fi
unset zprofile_local
