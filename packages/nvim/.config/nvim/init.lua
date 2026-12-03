-- Native settings
local config_group = vim.api.nvim_create_augroup("Dotfiles", { clear = true })

vim.g.mapleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true
vim.opt.winborder = "rounded"
vim.opt.laststatus = 3
vim.opt.showtabline = 2
vim.opt.showmode = false
vim.opt.showcmd = false
vim.opt.ruler = false
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.undofile = true
vim.opt.autoread = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.inccommand = "split"
vim.opt.clipboard = "unnamedplus"
vim.opt.cmdheight = 0
vim.opt.foldlevelstart = 99
vim.opt.fillchars:append({ eob = " ", diff = " " })

-- A single directory argument sets the working directory for a new session.
if vim.v.vim_did_enter == 0 and vim.fn.argc() == 1 and not vim.bo.modified then
  local directory = vim.api.nvim_buf_get_name(0)
  if vim.fn.isdirectory(directory) == 1 then
    vim.cmd.cd({ args = { directory }, magic = { file = false, bar = false } })
    vim.cmd.argdelete("*")
    vim.api.nvim_buf_delete(0, {})
    vim.bo.buflisted = false
    vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "BufLeave", "BufFilePost", "BufWritePost" }, {
      group = config_group,
      buffer = vim.api.nvim_get_current_buf(),
      desc = "List the startup buffer when it becomes a draft or file",
      callback = function(event)
        if vim.bo[event.buf].modified or vim.api.nvim_buf_get_name(event.buf) ~= "" then
          vim.bo[event.buf].buflisted = true
          return true
        end
      end,
    })
  end
end

-- Neovim 0.13 watches open files for changes.
if vim.fn.has("nvim-0.13") == 0 then
  vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
    group = config_group,
    desc = "Check for external file changes",
    command = "checktime",
  })
end

-- Packages
vim.pack.add({
  "https://github.com/oxfist/night-owl.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  { src = "https://github.com/nvim-tree/nvim-tree.lua", version = vim.version.range("1") },
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-telescope/telescope.nvim",
  "https://github.com/esmuellert/codediff.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = "main" },
  "https://github.com/kylechui/nvim-surround",
})

-- Appearance
local function style_highlights()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  for _, name in ipairs({ "LineNr", "CursorLineNr" }) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    hl.bold, hl.italic = false, false
    if hl.cterm then
      hl.cterm.bold, hl.cterm.italic = false, false
    end
    if name == "LineNr" then
      local fg = hl.fg or normal.fg
      local bg = hl.bg or normal.bg
      -- Move the inactive foreground slightly toward the theme's background.
      if fg and bg and not hl.reverse then
        hl.fg = 0
        for _, shift in ipairs({ 0, 8, 16 }) do
          local from = bit.band(bit.rshift(fg, shift), 255)
          local to = bit.band(bit.rshift(bg, shift), 255)
          hl.fg = hl.fg + bit.lshift(math.floor((7 * from + to) / 8 + 0.5), shift)
        end
      end
    end
    vim.api.nvim_set_hl(0, name, hl)
  end
  for _, name in ipairs({ "LineNrAbove", "LineNrBelow" }) do
    vim.api.nvim_set_hl(0, name, { link = "LineNr" })
  end

  if vim.g.colors_name == "night-owl" then
    local palette = require("night-owl.palette")
    local highlights = {
      TabLineSel = { fg = palette.fg, bg = palette.bg, overline = true },
      TabLine = { fg = palette.gray6, bg = palette.tab_inactive_bg },
      TabLineFill = { bg = palette.tab_inactive_bg },
      DotfilesTabSeparator = { fg = palette.blue14, bg = palette.tab_inactive_bg },
      NvimTreeNormal = { fg = palette.fg, bg = palette.folded_bg },
      NvimTreeNormalNC = { link = "NvimTreeNormal" },
      NvimTreeCursorLine = { bg = palette.blue3 },
      NvimTreeWinSeparator = { fg = palette.blue14, bg = palette.folded_bg },
      StatusLine = { fg = palette.fg, bg = palette.folded_bg, overline = true },
      DotfilesMode = { fg = palette.bg, bg = palette.blue, bold = true },
      DotfilesFiletype = { fg = palette.gray6 },
    }
    for name, hl in pairs(highlights) do
      vim.api.nvim_set_hl(0, name, hl)
    end
  else
    vim.api.nvim_set_hl(0, "DotfilesTabSeparator", { link = "WinSeparator" })
    vim.api.nvim_set_hl(0, "DotfilesMode", { link = "TabLineSel" })
    vim.api.nvim_set_hl(0, "DotfilesFiletype", { link = "StatusLine" })
  end
end

-- Night Owl initializes its highlight state in setup(), before loading colors.
vim.api.nvim_create_autocmd("ColorSchemePre", {
  group = config_group,
  pattern = "night-owl",
  callback = function()
    vim.g.colors_name = nil
    require("night-owl").setup()
  end,
})
local background = vim.o.background
vim.api.nvim_create_autocmd("ColorScheme", {
  group = config_group,
  callback = function()
    style_highlights()
    -- A theme can change 'background' without firing OptionSet.
    local devicons = package.loaded["nvim-web-devicons"]
    if devicons and background ~= vim.o.background then
      devicons.refresh()
    end
    background = vim.o.background
  end,
})
vim.cmd.colorscheme(vim.g.colors_name or "night-owl")

-- Plugin configuration
local tree = require("nvim-tree.api")
-- Setting up the explorer again closes its open windows.
if vim.g.NvimTreeSetup ~= 1 then
  require("nvim-tree").setup({
    disable_netrw = true,
    hijack_netrw = false,
    hijack_directories = { auto_open = false },
    on_attach = function(buf)
      tree.map.on_attach.default(buf)
      -- Preserve the existing macOS Trash action.
      vim.keymap.set({ "n", "x" }, "d", tree.fs.trash, { buffer = buf, desc = "Move to Trash" })
      vim.keymap.set({ "n", "x" }, "<Del>", tree.fs.trash, { buffer = buf, desc = "Move to Trash" })
    end,
    update_focused_file = { enable = true },
    filters = { git_ignored = false },
    view = { width = 24 },
    renderer = {
      root_folder_label = ":t",
      highlight_opened_files = "name",
      indent_markers = { enable = true },
      icons = {
        show = { git = false },
        glyphs = { folder = { arrow_closed = "›", arrow_open = "⌄" } },
      },
    },
  })
end

-- Native buffer tabs and global statusline.
local ui = {}
_G.DotfilesUI = ui

local function literal(text)
  return (vim.fn.strtrans(text):gsub("%%", "%%%%"))
end

local function tab_label(buf, width)
  local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
  name = name == "" and "[No Name]" or vim.fn.strtrans(name)
  local icon = require("nvim-web-devicons").get_icon(name, nil, { default = true })
  local marker = vim.bo[buf].modified and " ● " or " × "
  local room = width - vim.fn.strdisplaywidth(" " .. icon .. " " .. marker)
  if room < 2 then
    return literal(" " .. icon .. " "), ""
  end

  local short = vim.fn.strcharpart(name, 0, room)
  if short ~= name or vim.fn.strdisplaywidth(short) > room then
    while vim.fn.strdisplaywidth(short) >= room do
      short = vim.fn.strcharpart(short, 0, vim.fn.strchars(short) - 1)
    end
    short = short .. "…"
  end
  local label = " " .. icon .. " " .. short
  return literal(label), marker
end

function ui.select(buf)
  local explorer = tree.tree.winid()
  if vim.api.nvim_get_current_win() == explorer then
    local editor = vim.fn.win_getid(vim.fn.winnr("#"))
    if editor == 0 or editor == explorer then
      vim.cmd.vsplit()
    else
      vim.api.nvim_set_current_win(editor)
    end
  end
  vim.cmd.buffer({ args = { tostring(buf) }, mods = { hide = true } })
end

function ui.close(buf)
  local current = buf == vim.api.nvim_get_current_buf()
  if current then
    -- Switch first so :bdelete does not close the editor split beside the tree.
    local alternate = vim.fn.bufnr("#")
    if alternate == buf or vim.fn.buflisted(alternate) == 0 then
      alternate = -1
      for _, candidate in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
        if candidate.bufnr ~= buf then
          alternate = candidate.bufnr
          break
        end
      end
    end
    ui.select(alternate > 0 and alternate or vim.api.nvim_create_buf(true, false))
  end
  local ok, err = pcall(vim.cmd.bdelete, { args = { tostring(buf) }, mods = { confirm = true } })
  if current and vim.fn.buflisted(buf) == 1 then ui.select(buf) end
  -- :confirm bdelete raises E516 when the user cancels.
  if not ok and not tostring(err):find("E516:", 1, true) then error(err, 0) end
end

function ui.tabline()
  local current = vim.api.nvim_get_current_buf()
  local explorer = tree.tree.winid()
  local offset = 0
  if explorer and vim.fn.win_screenpos(explorer)[2] == 1 then
    local tree_width = vim.api.nvim_win_get_width(explorer)
    if tree_width < vim.o.columns then offset = tree_width + 1 end
  end
  if explorer and vim.api.nvim_win_get_buf(explorer) == current then
    current = vim.fn.winbufnr(vim.fn.winnr("#"))
  end

  local buffers = vim.fn.getbufinfo({ buflisted = 1 })
  local active = 1
  for i, buf in ipairs(buffers) do
    if buf.bufnr == current then active = i end
  end
  local available = vim.o.columns - offset
  local count = math.min(#buffers, math.max(1, math.floor(available / 16)))
  if count == 0 then return "%#TabLineFill#" end

  local first = math.max(1, math.min(active - math.floor(count / 2), #buffers - count + 1))
  local width = math.min(24, math.floor(available / count))
  local separator = "│"
  local separator_width = vim.fn.strdisplaywidth(separator)
  local labels = {}
  if offset > 0 then
    labels[1] = "%#NvimTreeNormal#" .. string.rep(" ", offset)
  end
  for i = first, first + count - 1 do
    local buf = buffers[i].bufnr
    local label, marker = tab_label(buf, width - separator_width)
    local hl = buf == current and "TabLineSel" or "TabLine"
    labels[#labels + 1] = ("%%#%s#%%%d@v:lua.DotfilesUI.select@%s%%X%%%d@v:lua.DotfilesUI.close@%s%%X")
      :format(hl, buf, label, buf, marker)
    labels[#labels + 1] = "%#DotfilesTabSeparator#" .. separator
  end
  return table.concat(labels) .. "%#TabLineFill#"
end

local mode_names = {
  n = "NORMAL", i = "INSERT", v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK",
  c = "COMMAND", R = "REPLACE", s = "SELECT", S = "S-LINE", ["\19"] = "S-BLOCK",
  t = "TERMINAL", r = "PROMPT", ["!"] = "SHELL",
}

function ui.statusline()
  local mode = mode_names[vim.fn.mode()] or "NORMAL"
  local parts = { "%#DotfilesMode#  " .. mode .. "  %*" }
  local git = vim.b.gitsigns_status_dict or {}
  if git.head and git.head ~= "" then
    parts[#parts + 1] = "%#Keyword#  " .. literal(git.head) .. " %*"
  end
  for _, change in ipairs({
    { git.added, "+", "DiagnosticOk" },
    { git.changed, "~", "DiagnosticWarn" },
    { git.removed, "-", "DiagnosticError" },
  }) do
    if change[1] and change[1] > 0 then
      parts[#parts + 1] = ("%%#%s# %s%d%%*"):format(change[3], change[2], change[1])
    end
  end
  local diagnostics = vim.diagnostic.count(0)
  for level, name in ipairs({ "Error", "Warn", "Info", "Hint" }) do
    if diagnostics[level] then
      parts[#parts + 1] = ("%%#Diagnostic%s# %s:%d%%*"):format(name, name:sub(1, 1), diagnostics[level])
    end
  end
  local filetype = vim.bo.filetype
  if filetype == "sh" then filetype = "Shell" end
  parts[#parts + 1] = "%<%=%#DotfilesFiletype#" .. literal(filetype) .. "%*    %l:%c   %P "
  return table.concat(parts)
end

vim.opt.tabline = "%!v:lua.DotfilesUI.tabline()"
vim.opt.statusline = "%!v:lua.DotfilesUI.statusline()"

require("telescope").setup()

require("codediff").setup({
  diff = { filler_text = "" },
  keymaps = {
    view = { discard_hunk = false, toggle_compact = false },
    explorer = { restore = false },
  },
})

require("gitsigns").setup({
  on_attach = function(buf)
    local signs = require("gitsigns")
    vim.keymap.set("n", "]h", function() signs.nav_hunk("next") end, { buffer = buf, desc = "Next Git hunk" })
    vim.keymap.set("n", "[h", function() signs.nav_hunk("prev") end, { buffer = buf, desc = "Previous Git hunk" })
  end,
})

require("nvim-treesitter-textobjects").setup()
require("nvim-surround").setup()

vim.treesitter.language.register("angular", "htmlangular")

-- Language tooling
vim.opt.autocomplete = true
vim.opt.completeopt = { "menuone", "noselect", "fuzzy", "popup" }
vim.diagnostic.config({ virtual_text = false, severity_sort = true })

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    },
  },
})
-- Use the workspace's Angular server when it provides one.
local angular_cmd = vim.lsp.config.angularls.cmd
vim.lsp.config("angularls", {
  cmd = function(dispatchers, config)
    if config.root_dir then
      local local_cmd = vim.fs.joinpath(config.root_dir, "node_modules/.bin/ngserver")
      if vim.fn.executable(local_cmd) == 1 then
        return vim.lsp.rpc.start({
          local_cmd, "--stdio",
          "--tsProbeLocations", config.root_dir,
          "--ngProbeLocations", config.root_dir,
        }, dispatchers)
      end
    end
    return angular_cmd(dispatchers, config)
  end,
})
vim.lsp.enable({ "angularls", "ts_ls", "pyright", "lua_ls", "shuck", "clangd", "gopls" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = config_group,
  desc = "Enable native LSP completion, inlay hints, and navigation",
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
    end
    if client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
    end
    if client:supports_method("textDocument/definition") then
      vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = event.buf, desc = "Go to LSP definition" })
    end
    if client:supports_method("textDocument/declaration") then
      vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = event.buf, desc = "Go to LSP declaration" })
    end
  end,
})

-- Keymaps
local function project_root()
  return vim.fs.root(0, ".git") or vim.fn.getcwd()
end

vim.api.nvim_create_autocmd("QuitPre", {
  group = config_group,
  desc = "Close the explorer with the last editing window",
  callback = function()
    local explorer = tree.tree.winid()
    local editor = vim.api.nvim_get_current_win()
    if not explorer or explorer == editor or vim.bo.modified then
      return
    end
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if win ~= editor and win ~= explorer and vim.api.nvim_win_get_config(win).relative == "" then
        return
      end
    end
    tree.tree.close_in_this_tab()
  end,
})

local function find_files()
  require("telescope.builtin").find_files({
    cwd = project_root(),
    find_command = { "rg", "--files", "--hidden", "--glob", "!.git" },
  })
end

local function search_project()
  require("telescope.builtin").live_grep({
    cwd = project_root(),
    additional_args = { "--hidden", "--glob", "!.git" },
  })
end

vim.keymap.set("n", "<leader><space>", find_files, { desc = "Find project files" })
vim.keymap.set("n", "<leader>/", search_project, { desc = "Search project text" })
vim.keymap.set("n", "<leader>,", "<cmd>Telescope buffers<cr>", { desc = "Find open buffers" })
vim.keymap.set("n", "<leader>:", "<cmd>Telescope commands<cr>", { desc = "Find commands" })
vim.keymap.set("n", "<leader>e", function()
  tree.tree.toggle({ path = project_root(), find_file = true })
end, { desc = "Toggle file explorer" })
vim.keymap.set("n", "<leader>gd", "<cmd>CodeDiff<cr>", { desc = "Open Git diff" })
vim.keymap.set("n", "<leader>gp", "<cmd>Gitsigns preview_hunk<cr>", { desc = "Preview Git hunk" })
vim.keymap.set("n", "<leader>cf", vim.lsp.buf.format, { desc = "Format current file with LSP" })
vim.keymap.set("n", "<leader>x", vim.diagnostic.setqflist, { desc = "Open diagnostics in quickfix" })
vim.keymap.set("n", "<C-s>", "<cmd>write<cr>", { desc = "Save file" })

for key, object in pairs({ f = "function", c = "class", a = "parameter", l = "loop", i = "conditional" }) do
  for prefix, scope in pairs({ i = "inner", a = "outer" }) do
    vim.keymap.set({ "x", "o" }, prefix .. key, function()
      require("nvim-treesitter-textobjects.select").select_textobject("@" .. object .. "." .. scope, "textobjects")
    end, { desc = ("Select %s %s"):format(scope, object) })
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = config_group,
  desc = "Enable Treesitter highlighting, folding, and supported function motions",
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" or not pcall(vim.treesitter.start, event.buf) then
      return
    end
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"

    local lang = vim.treesitter.language.get_lang(event.match)
    if #vim.api.nvim_get_runtime_file("queries/" .. lang .. "/textobjects.scm", false) == 0 then return end
    local move = require("nvim-treesitter-textobjects.move")
    vim.keymap.set({ "n", "x", "o" }, "]m", function()
      move.goto_next_start("@function.outer", "textobjects")
    end, { buffer = event.buf, desc = "Next function" })
    vim.keymap.set({ "n", "x", "o" }, "[m", function()
      move.goto_previous_start("@function.outer", "textobjects")
    end, { buffer = event.buf, desc = "Previous function" })
  end,
})
