local function is_marimo(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, 200, false)
  for _, line in ipairs(lines) do
    if line:match("^```python {%.marimo") then
      return true
    end
  end
  return false
end

local function detach_markdown_lsp(args)
  local client = vim.lsp.get_client_by_id(args.data.client_id)
  if client and client.name == "marksman" and is_marimo(args.buf) then
    vim.schedule(function()
      vim.lsp.buf_detach_client(args.buf, client.id)
    end)
  end
end

return {
  "jmbuhr/otter.nvim",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  lazy = true,
  opts = {},
  init = function()
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "markdown",
      callback = function(args)
        if is_marimo(args.buf) then
          require("otter").activate({ "python" })
          vim.keymap.set({ "n", "x" }, "<leader>ca", function()
            require("marimo.code_action").run()
          end, { buffer = args.buf, desc = "Code Action (marimo)" })
        end
      end,
    })
    vim.api.nvim_create_autocmd("LspAttach", { callback = detach_markdown_lsp })
  end,
}
