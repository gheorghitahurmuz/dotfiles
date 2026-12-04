# Homebrew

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
