vim.filetype.add({ extension = { ned = "ned" } })

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("NedFiletype", { clear = true }),
  pattern = "ned",
  callback = function(ev)
    vim.bo[ev.buf].commentstring = "// %s"
    vim.bo[ev.buf].cindent = true
    vim.bo[ev.buf].shiftwidth = 4
    vim.bo[ev.buf].expandtab = true
  end,
})

local project_markers = { "Ned_ls.toml", ".nedfolders", ".oppbuildspec" }

-- .ini files outside an OMNeT++ project must not start ned_ls, so dosini only
-- attaches when a project marker exists; .ned files fall back to the file's dir.
local function ned_root(bufnr, on_dir)
  local root = vim.fs.root(bufnr, project_markers)
  if root then
    return on_dir(root)
  end
  if vim.bo[bufnr].filetype == "ned" then
    on_dir(vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
  end
end

return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      ned_ls = {
        mason = false,
        cmd = { vim.fn.expand("~/.local/bin/ned_ls") },
        filetypes = { "ned", "dosini" },
        root_dir = ned_root,
        capabilities = {
          workspace = { didChangeWatchedFiles = { dynamicRegistration = true } },
        },
      },
    },
  },
}
