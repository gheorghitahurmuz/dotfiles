# Stow

Run from the repository root. Link one package:

```sh
stow --restow zsh
```

Check and relink all packages in the main worktree:

```sh
dotfiles sync
```

`dotfiles doctor` checks the current links, Stow conflicts, Homebrew
dependencies, and mise. For installation readiness before linking, use
`dotfiles doctor --preflight`. Blocking issues return exit code 1.

The installer and CLI use the repository's Stow rules. Their conflict checks
and relinking ignore personal Stow defaults in the home directory.

Back up and reconcile conflicting files before linking. `stow --adopt` moves
existing files into the repository and can replace its configuration.

Configuration targets `~/.config`; a different `XDG_CONFIG_HOME` needs review.

Directory folding is disabled so local files stay outside the repository.
The installer restows existing links, which unfolds old directory links.
