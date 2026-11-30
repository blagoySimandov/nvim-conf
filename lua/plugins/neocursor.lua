local function register_tab_accept()
  LazyVim.cmp.actions.ai_accept = function()
    if not require("neocursor").accept() then
      return
    end
    return true
  end
end

local function prefer_suggestion_over_snippet()
  local snippet_forward = LazyVim.cmp.actions.snippet_forward
  LazyVim.cmp.actions.snippet_forward = function()
    local nc = package.loaded["neocursor"]
    if nc and nc.has_suggestion() then
      return
    end
    return snippet_forward()
  end
end

local function toggle()
  local nc = require("neocursor")
  if vim.g.neocursor_stopped then
    nc.start()
    vim.g.neocursor_stopped = false
    vim.notify("neocursor started")
  else
    nc.stop()
    vim.g.neocursor_stopped = true
    vim.notify("neocursor stopped")
  end
end

local function register_commands()
  local nc = require("neocursor")
  vim.api.nvim_create_user_command("NeocursorStop", function()
    nc.stop()
    vim.g.neocursor_stopped = true
  end, { desc = "stop neocursor sidecar" })
  vim.api.nvim_create_user_command("NeocursorStart", function()
    nc.start()
    vim.g.neocursor_stopped = false
  end, { desc = "start neocursor sidecar" })
  vim.api.nvim_create_user_command("NeocursorToggle", toggle, { desc = "toggle neocursor" })
end

return {
  "teocns/neocursor.nvim",
  event = "InsertEnter",
  cmd = { "NeocursorStop", "NeocursorStart", "NeocursorToggle" },
  build = 'uv run --with "httpx[http2]" python -c "import httpx"',
  opts = {
    map_tab = false,
    map_partial = "<C-j>",
  },
  init = function()
    register_tab_accept()
    prefer_suggestion_over_snippet()
  end,
  config = function(_, opts)
    require("neocursor").setup(opts)
    register_commands()
  end,
}
