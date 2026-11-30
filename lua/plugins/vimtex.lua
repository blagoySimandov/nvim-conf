return {
  {
    "lervag/vimtex",
    init = function()
      vim.g.vimtex_compiler_method = "tectonic"
      vim.g.vimtex_compiler_tectonic = {
        out_dir = "build",
        options = { "--keep-logs", "--synctex" },
      }
      vim.g.vimtex_view_method = vim.fn.isdirectory("/Applications/Skim.app") == 1 and "skim" or "general"
    end,
  },
}
