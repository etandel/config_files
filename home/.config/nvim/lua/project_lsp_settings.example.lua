-- Copy to project_lsp_settings.lua (gitignored) and fill in machine-specific projects.
-- LSP settings per project, keyed by the Go module path in go.mod (the same in every
-- worktree and from any start folder). For a project without go.mod, use the name of
-- its root folder. Each server entry has the same shape as a .nlsp-settings/<server>.json
-- file; such a file in the project root still wins.
local function go_tags(tags)
  -- server name, then the gopls settings section
  return { gopls = { gopls = { buildFlags = { "-tags=" .. tags } } } }
end

return {
  ["github.com/example/some-service"] = go_tags("integration"),
}
