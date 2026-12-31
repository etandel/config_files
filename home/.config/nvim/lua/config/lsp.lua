-- Merges project settings (lua/project_lsp_settings.lua, optional and not in git; see the .example file), then <root>/.nlsp-settings/<server>.json.
local function project_id(root)
  local gomod = root .. "/go.mod"
  if vim.fn.filereadable(gomod) == 1 then
    for _, line in ipairs(vim.fn.readfile(gomod, "", 20)) do
      local module = line:match("^module%s+(%S+)")
      if module then return module end
    end
  end
  return vim.fs.basename(root)
end

local function load_local_settings(client)
  local root = client.config.root_dir
  if not root then return end
  local merged = vim.deepcopy(client.settings or {})

  local ok_proj, projects = pcall(require, "project_lsp_settings")
  local by_project = ok_proj and projects[project_id(root)] or {}
  merged = vim.tbl_deep_extend("force", merged, by_project[client.name] or {})

  local path = root .. "/.nlsp-settings/" .. client.name .. ".json"
  if vim.fn.filereadable(path) == 1 then
    local ok, file_settings = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
    if ok then
      merged = vim.tbl_deep_extend("force", merged, file_settings)
    else
      vim.notify("cannot read " .. path .. ": " .. file_settings, vim.log.levels.WARN)
    end
  end

  if vim.deep_equal(merged, client.settings or {}) then return end
  client.settings = merged
  client:notify("workspace/didChangeConfiguration", { settings = client.settings })
end

-- Buffer-local setup for every attached client.
--
-- This is an LspAttach autocmd and not an on_attach passed to vim.lsp.config("*"):
-- a server's own lspconfig spec may define on_attach, and the merge replaces ours
-- instead of chaining it, so these mappings silently vanished in pyright,
-- rust_analyzer and ts_ls buffers. LspAttach fires for every client regardless.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_attach", { clear = true }),
  callback = function(args)
    local bufnr = args.buf
    vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"

    -- Mappings.
    local opts = { noremap=true, silent=true, buffer=bufnr }
    vim.keymap.set('n', '<leader>G', vim.lsp.buf.declaration, opts)
    vim.keymap.set('n', '<leader>g', vim.lsp.buf.definition, opts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
    -- Python buffers keep K for pydoc (see init.lua), so hover moves to <leader>K there.
    vim.keymap.set('n', vim.bo[bufnr].filetype == "python" and '<leader>K' or 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)
    vim.keymap.set('n', '<space>wl', function() print(vim.inspect(vim.lsp.buf.list_workspace_folders())) end, opts)
    vim.keymap.set('n', '<leader>D', vim.lsp.buf.type_definition, opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set('n', '<leader>R', require("fzf-lua").lsp_references, opts)
    vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, opts)
    vim.keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1, float = true }) end, opts)
    vim.keymap.set('n', ']d', function() vim.diagnostic.jump({ count = 1, float = true }) end, opts)
    vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, opts)

    vim.keymap.set("n", "<leader>f", function() vim.lsp.buf.format {async = true} end, opts)

    vim.cmd [[
    hi LspReferenceRead cterm=bold ctermbg=red guibg=LightYellow
    hi LspReferenceText cterm=bold ctermbg=red guibg=LightYellow
    hi LspReferenceWrite cterm=bold ctermbg=red guibg=LightYellow
    ]]
    local group = vim.api.nvim_create_augroup("lsp_document_highlight_" .. bufnr, { clear = true })
    vim.api.nvim_create_autocmd("CursorHold", { group = group, buffer = bufnr, callback = vim.lsp.buf.document_highlight })
    vim.api.nvim_create_autocmd("CursorMoved", { group = group, buffer = bufnr, callback = vim.lsp.buf.clear_references })
  end,
})

-- nvim-lspconfig now only supplies the per-server defaults (its lsp/ directory).
vim.lsp.config("*", { on_init = load_local_settings })
vim.lsp.config("elixirls", { cmd = { vim.fn.expand("~/sw/elixir-ls/language_server.sh") } })
vim.lsp.enable({ "pyright", "rust_analyzer", "ts_ls", "gopls", "dhall_lsp_server", "elixirls" })
