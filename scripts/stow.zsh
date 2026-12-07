dotfiles_stow() (
    local repo_dir=$1 action=$2
    shift 2
    local package
    local -a packages=()

    if ! (( $+commands[stow] )); then
        print -u2 'GNU Stow is missing. Install it with brew install stow.'
        return 1
    fi

    for package in "$repo_dir"/packages/*(/N); do
        if [[ ${package:t} == -* ]]; then
            print -u2 "Invalid Stow package name: ${package:t}"
            return 1
        fi
        packages+=("${package:t}")
    done
    if (( ! ${#packages} )); then
        print -u2 "No Stow packages found in $repo_dir/packages."
        return 1
    fi

    builtin cd -- "$repo_dir/packages" || return 1
    # Use the repository's Stow rules, even if the user has --adopt in ~/.stowrc.
    HOME="$repo_dir" command stow --no-folding "$action" \
        --dir="$repo_dir/packages" --target="$HOME" "$@" "${packages[@]}"
)
