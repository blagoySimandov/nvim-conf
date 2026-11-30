return {
  "neovim/nvim-lspconfig",
  opts = {
    inlay_hints = { enabled = false },
    diagnostics = {
      float = {
        close_events = { "CursorMoved", "CursorMovedI", "InsertCharPre", "BufLeave", "WinScrolled" },
      },
    },
    setup = {
      rust_analyzer = function()
        return true
      end,
    },
    servers = {
      gopls = {
        cmd = { "gopls" },
      },
      ruff = {
        on_attach = function(client)
          client.server_capabilities.documentFormattingProvider = false
        end,
      },
      vhdl_ls = {},
      denols = { mason = false },
    },
  },
}
