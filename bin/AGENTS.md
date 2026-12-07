# dotfiles CLI

Applies to the `dotfiles` command and its subcommands in this directory. The
root [AGENTS.md](../AGENTS.md) still applies.

## Scope

- Each subcommand does one thing the repository needs. Do not pass unknown
  commands through to the underlying tool; users run that tool directly.
- `brew` and `mise` only declare an entry in their configuration, then install
  it. Upgrades, removals, and other operations stay outside the CLI.
- An executable cannot change the calling shell's state, such as its working
  directory. Do not add commands that need it or shell functions to support them.

## Adding a command

- Add an executable `dotfiles-<name>` with a `#!/usr/bin/env -S zsh -f` shebang.
- List it in the `case` and help in `dotfiles`. Add it to `validate_repo` in
  `install.sh` only if the installer runs it.
- Mention it in the relevant tool note in `docs/`. Run it through `PATH`
  (`dotfiles <name>`), not by repository path.

## File structure

Keep every executable in this order:

1. `main()`: parses arguments and dispatches. It receives the repository root as
   its first argument.
2. `usage()`: help text in a quoted heredoc.
3. Helper functions, each with explicit inputs as arguments. Do not read a
   caller's local variables.
4. `error()`: prints `dotfiles <name>: <message>` to stderr.
5. The entry point:

   ```zsh
   if [[ -z ${DOTFILES_PATH:-} ]]; then
       error 'DOTFILES_PATH is not set.'
       exit 1
   fi
   main "${DOTFILES_PATH:A}" "$@"
   ```

Require `DOTFILES_PATH`; never derive the repository from the script's location.
Name the repository root `root` inside functions. The `dotfiles` dispatcher
passes `bin_dir` instead. Doctor reports through `ok`, `warn`, and `fail`, and
prints the missing `DOTFILES_PATH` error directly.

## Behavior

- Keep dispatch and option parsing explicit in `main()` or the subcommand's
  entry function, separate from configuration writes.
- `help`, `-h`, and `--help` print `usage` to stdout and exit 0.
- Invalid arguments print `usage` to stderr and exit 2. An unknown command first
  prints `error "Unknown command '<name>'."`.
- Runtime failures use `error()` and exit 1, or propagate the tool's status.
- Lock state under `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/` before
  writing shared configuration, and validate a file before replacing it.
- Prefer readable expansions. Split nested parameter expansions into named
  steps with a short comment.

## Verification

Run `zsh -n bin/dotfiles*`. Exercise each changed command with no arguments, `--help`,
an unknown command, and invalid arguments; check the exit status and whether
output goes to stdout or stderr. Avoid real installs or relinking unless the
task calls for them; say when they were skipped.
