# Homebrew

Declare and install a package from the main worktree:

```sh
dotfiles brew install --cask firefox
dotfiles brew install --local --trust --trust-dependency openai/tools/softnet openai/tools/tart
dotfiles brew install --args HEAD neovim
```

By default, the declaration goes into the shared Brewfile. `--local` selects
the private Brewfile and preserves an existing Stow link. The CLI first checks
that the formula or cask exists, without tapping or installing anything, so a
misspelled name is never saved. Tap a third-party tap before installing its
packages. It then saves the declaration and runs `brew bundle install
--no-upgrade` against the combined configuration. If installation fails, rerun
the command to retry. The CLI only adds lines: to change the options of a
declared package or the trust of an existing `tap` line, edit the Brewfile.
Run `dotfiles brew install --help` for install options.

Keep machine-specific packages in `~/.config/Brewfile.local`:

```sh
mkdir -p ~/.config
cp -i docs/Brewfile.local.example ~/.config/Brewfile.local
```

Edit it for this Mac. It is unversioned and works before the first installation.

Install declared packages:

```sh
brew bundle install --no-upgrade
```

Review undeclared packages before removing them:

```sh
brew bundle cleanup
brew bundle cleanup --force
```

The last command removes packages without confirmation. Zsh sets
`HOMEBREW_BUNDLE_FILE=$XDG_CONFIG_HOME/Brewfile`. The shared Brewfile loads
`Brewfile.local` from the directory of `HOMEBREW_BUNDLE_FILE`, or from its own
directory when the variable is unset. The installer exports the same default.
In other shells, pass `--file="$HOME/.config/Brewfile"` explicitly.

Doctor reports missing declared packages with `brew bundle check` but does not
install or update anything. Missing packages are warnings. Brewfile parsing and
Homebrew operational errors are blocking issues.

The installer skips upgrades of existing packages. Dependencies may still require
updates. Run `brew bundle upgrade` explicitly to update declared packages.

In a VM, the installer skips App Store apps automatically using
`HOMEBREW_BUNDLE_MAS_SKIP`. Other packages install normally.
