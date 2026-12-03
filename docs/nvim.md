# Neovim

This configuration targets Neovim 0.13. The Brewfile installs Neovim from
`HEAD` on fresh setups. If Homebrew already has the stable release installed,
switch with `brew unlink neovim && brew install --HEAD neovim`. Native
multicursor editing and filesystem-triggered reloads require 0.13.

## Setup

The Brewfile supplies Git, ripgrep, the Tree-sitter CLI, LuaLS, Pyright,
TypeScript Language Server, gopls, and a Nerd Font. mise supplies Node,
Angular Language Server, and Shuck for Bash and Zsh. Parser builds use curl,
tar, and the C compiler from Apple's Command Line Tools.

If Doctor reports a conflict with a local `nvim-pack-lock.json`, back up the
local file before running `stow --restow nvim`. The managed lockfile pins plugin
revisions. Confirm plugin installation on first launch, then install the parsers
you use:

```vim
:TSInstall angular bash css diff go html javascript json python regex toml tsx typescript yaml zsh
```

CodeDiff fetches its matching prebuilt macOS library on first use. Treesitter
parsers are built on request. After a Treesitter update, run `:TSUpdate`.
Use `:lua vim.pack.update()` to review plugin updates and `:write` to apply
them. After pulling a changed lockfile, restart and run
`:lua vim.pack.update(nil, { target = "lockfile" })`.

## Navigation and review

- Space is the leader. Use `:Telescope keymaps` to find mappings or
  `:Telescope builtin` to browse pickers. Project search includes dotfiles
  and respects ignore files. The explorer follows the current file and uses
  the macOS Trash for `d` and Delete.
- `:CodeDiff` shows unstaged and staged groups. `:CodeDiff --staged` shows
  only the index. Use `[c` and `]c` for changes, `[f` and `]f` for files,
  and `g?` for CodeDiff help.
- In an ordinary Git buffer, use `[h` and `]h` to move between hunks.
  `:Gitsigns stage_hunk` stages a hunk and `:Gitsigns reset_hunk` restores its
  content in the buffer.

## Appearance

Night Owl is the default. The native tabline separates buffers with vertical
dividers. Night Owl adds an overline to the active tab and the global
statusline when the terminal supports it. Click a tab to switch buffers or its
close button to close it. Space comma opens the buffer picker when tabs run
out of room. Tab and file explorer icons require a Nerd Font. The statusline
shows the mode, Git changes from Gitsigns, diagnostics, and cursor position.
With `cmdheight=0`, the command line appears on demand.

Launching with a single directory, such as `nvim .`, sets the working
directory and starts with an empty editor. The startup buffer gets a tab
when you edit it. Use Space e to open the file explorer. With Night Owl, it
shares a background color with the statusline. Use `:colorscheme` to switch
themes without restarting.

## Language tooling

- TypeScript and Angular prefer workspace executables in `node_modules/.bin`.
  Use an Angular Language Server version compatible with the project's
  Angular and TypeScript versions.
- Native LSP completion triggers on server-defined characters. Use
  Ctrl+X Ctrl+O to request it, Ctrl+Y to accept, and Tab to advance through
  snippet placeholders. `K` shows hover and insert-mode Ctrl+S shows signature
  help. `:checkhealth vim.lsp` lists server configurations and active clients.
- Space c f requests LSP formatting. Use the project's own formatting
  command when it specifies Prettier, ESLint, Ruff, or another formatter.
- Treesitter text objects depend on the language's queries. Only buffers
  with function queries get the `[m` and `]m` function motions.

## Sources

- [vim.pack](https://neovim.io/doc/user/pack/) documents plugin updates and the lockfile.
- [Night Owl](https://github.com/oxfist/night-owl.nvim) provides the colorscheme.
- [nvim-tree](https://github.com/nvim-tree/nvim-tree.lua) provides the explorer.
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) provides parser versions and queries.
- [CodeDiff](https://github.com/esmuellert/codediff.nvim) documents the review UI and native library.
- [Lualine](https://github.com/nvim-lualine/lualine.nvim) documents the previous plugin's statusline sections and theme integration.
- [mini.statusline](https://github.com/nvim-mini/mini.statusline) documents the previous statusline.
- [mini.nvim](https://github.com/nvim-mini/mini.nvim) and [Diffview Plus](https://github.com/dlyongemallo/diffview-plus.nvim) document the previous plugins.
