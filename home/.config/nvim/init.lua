-- Plugins --------------------------------------------------------------------

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    -- nvim-treesitter only works with the parser versions it pins, so update them with the plugin.
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
      vim.cmd("TSUpdate")
    end
  end,
})

vim.g.coq_settings = {}

local gh = function(repo) return "https://github.com/" .. repo end
vim.pack.add({
  gh("neovim/nvim-lspconfig"),
  gh("scrooloose/nerdtree"),
  gh("tpope/vim-surround"),
  gh("ibhagwan/fzf-lua"),

  { src = gh("ms-jpq/coq_nvim"), version = "coq" },
  { src = gh("ms-jpq/coq.artifacts"), version = "artifacts" },
  { src = gh("ms-jpq/coq.thirdparty"), version = "3p" },

  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  { src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
  gh("pest-parser/pest.vim"), -- nvim has no pest filetype and nvim-treesitter no pest parser
  gh("mattn/emmet-vim"),

  -- themes
  gh("sainnhe/sonokai"),
}, { confirm = false })

-- Options --------------------------------------------------------------------

local o = vim.opt
o.smartindent = true
o.tildeop = true -- make tilde (~) behave like an operator
o.number = true
o.splitbelow = true
o.splitright = true

o.expandtab = true
o.tabstop = 4
o.softtabstop = 4
o.shiftwidth = 4

o.foldmethod = "indent"
o.foldlevel = 1
o.foldnestmax = 10
o.foldenable = false -- don't fold by default

o.hlsearch = false
o.guicursor:append("a:blinkon0") -- don't wake up the system with a blinking cursor

o.completeopt = { "menuone", "noinsert", "noselect" }
o.shortmess:append("c")

-- Reload files that changed outside nvim.
vim.api.nvim_create_autocmd("FocusGained", { command = "checktime" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "go", "proto" },
  callback = function()
    vim.bo.expandtab = false
    vim.bo.tabstop = 4
    vim.bo.shiftwidth = 4
  end,
})

-- Mappings -------------------------------------------------------------------

for _, key in ipairs({ "<Up>", "<Down>", "<Left>", "<Right>", "<F1>" }) do
  vim.keymap.set("", key, "<nop>")
end

vim.keymap.set("i", "<Tab>", function() return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>" end, { expr = true })
vim.keymap.set("i", "<S-Tab>", function() return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>" end, { expr = true })

-- K shows the full pydoc page for the symbol under the cursor, which is what nvim's
-- python ftplugin means K to do: it sets keywordprg to pydoc. The builtin K passes it
-- <cword> though, so `heapq.heapify` would go in as `heapify` and find nothing.
-- LSP hover moves to <Leader>K in python buffers (see lua/config/lsp.lua): for the
-- stdlib it only carries a docstring when the function has pure-Python source, since
-- typeshed stubs have none and pyright reads the .py sitting next to them, so
-- C-implemented ones (math.sqrt, itertools.chain) come back as types only.
local function pydoc(name)
  if name == "" then return nil end
  local py = vim.fn.executable("python") == 1 and "python" or "python3"
  local res = vim.system({ py, "-m", "pydoc", name }, { text = true }):wait()
  local out = res.stdout or ""
  if res.code ~= 0 or out == "" or out:match("^No Python documentation found") then return nil end
  return out
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function(ev)
    vim.keymap.set("n", "K", function()
      -- <cexpr> keeps the dotted path, <cword> is the fallback for a bare name.
      local expr, word = vim.fn.expand("<cexpr>"), vim.fn.expand("<cword>")
      local name = expr
      local out = pydoc(expr)
      if not out and word ~= expr then
        name, out = word, pydoc(word)
      end
      if not out then
        vim.notify("no pydoc for " .. (expr ~= "" and expr or "<nothing under the cursor>"), vim.log.levels.WARN)
        return
      end
      vim.cmd("new")
      local buf = vim.api.nvim_get_current_buf()
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(out, "\n"))
      vim.api.nvim_buf_set_name(buf, "pydoc://" .. name)
      local bo = vim.bo[buf]
      bo.buftype, bo.bufhidden, bo.swapfile, bo.modifiable, bo.modified = "nofile", "wipe", false, false, false
      vim.api.nvim_win_set_cursor(0, { 1, 0 })
      vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, nowait = true })
    end, { buffer = ev.buf, desc = "pydoc for the symbol under the cursor" })
  end,
})

-- Looks ----------------------------------------------------------------------

if vim.g.neovide then
  o.guifont = "JetBrains_Mono:h8"
  vim.g.neovide_remember_window_size = false
  vim.g.neovide_scale_factor = 1.0
  vim.g.neovide_position_animation_length = 0.0
  vim.g.neovide_scroll_animation_length = 0.0
end
vim.cmd.colorscheme("sonokai")

-- Plugin settings ------------------------------------------------------------

vim.keymap.set("", "<C-n>", "<cmd>NERDTreeToggle<CR>")
vim.g.NERDTreeIgnore = { [[\.pyc$]], [[\~$]] }

local fzf = require("fzf-lua")
fzf.setup({
  actions = {
    -- `true` keeps the default actions; alt-q sends only the selected items.
    files = { true, ["ctrl-q"] = { fn = fzf.actions.file_sel_to_qf, prefix = "select-all" } },
  },
})
vim.keymap.set("n", "<Leader>t", function() fzf.files({ hidden = false }) end)
vim.keymap.set("n", "<Leader>T", function() fzf.files({ hidden = true, no_ignore = true }) end)
vim.keymap.set("n", "<Leader>b", fzf.buffers)
vim.keymap.set("n", "<Leader>j", fzf.jumps)
vim.keymap.set("n", "<Leader>/", fzf.live_grep)
vim.keymap.set("n", "<Leader>*", fzf.grep_cword)

require("nvim-treesitter").install({
  "python", "go", "gomod", "gosum", "rust", "typescript", "tsx", "javascript", "json", "yaml",
  "lua", "vim", "vimdoc", "html", "css", "elixir", "heex", "eex", "proto", "sql", "bash",
  "markdown", "markdown_inline", "dhall",
})
-- Nvim ships no Elixir indent rules, so use the (experimental) treesitter ones there.
local ts_indent = { elixir = true, heex = true }
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) and ts_indent[ev.match] then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require("nvim-treesitter-textobjects").setup({
  select = { lookahead = true, selection_modes = { ["@function.outer"] = "V", ["@class.outer"] = "V" } },
  move = { set_jumps = true },
})
local select = require("nvim-treesitter-textobjects.select")
for keys, capture in pairs({
  af = "@function.outer", ["if"] = "@function.inner",
  ac = "@class.outer", ic = "@class.inner", -- a Go type declaration counts as a class
  aa = "@parameter.outer", ia = "@parameter.inner",
}) do
  vim.keymap.set({ "x", "o" }, keys, function() select.select_textobject(capture, "textobjects") end)
end

local move = require("nvim-treesitter-textobjects.move")
for keys, m in pairs({
  ["]m"] = { move.goto_next_start, "@function.outer" }, ["[m"] = { move.goto_previous_start, "@function.outer" },
  ["]M"] = { move.goto_next_end, "@function.outer" }, ["[M"] = { move.goto_previous_end, "@function.outer" },
  ["]]"] = { move.goto_next_start, "@class.outer" }, ["[["] = { move.goto_previous_start, "@class.outer" },
  ["]a"] = { move.goto_next_start, "@parameter.inner" }, ["[a"] = { move.goto_previous_start, "@parameter.inner" },
}) do
  vim.keymap.set({ "n", "x", "o" }, keys, function() m[1](m[2], "textobjects") end)
end

local swap = require("nvim-treesitter-textobjects.swap")
vim.keymap.set("n", "<Leader>a", function() swap.swap_next("@parameter.inner") end)
vim.keymap.set("n", "<Leader>A", function() swap.swap_previous("@parameter.inner") end)

-- ; and , also repeat the moves above; f/F/t/T must go through the same module to stay repeatable.
local repeat_move = require("nvim-treesitter-textobjects.repeatable_move")
vim.keymap.set({ "n", "x", "o" }, ";", repeat_move.repeat_last_move)
vim.keymap.set({ "n", "x", "o" }, ",", repeat_move.repeat_last_move_opposite)
vim.keymap.set({ "n", "x", "o" }, "f", repeat_move.builtin_f_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "F", repeat_move.builtin_F_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "t", repeat_move.builtin_t_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "T", repeat_move.builtin_T_expr, { expr = true })

vim.g.user_emmet_install_global = 0
vim.api.nvim_create_autocmd("FileType", { pattern = { "html", "css" }, command = "EmmetInstall" })

require("coq")
require("config.lsp")
