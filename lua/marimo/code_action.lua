local M = {}

local function otter_buffer(main)
  local keeper = require("otter.keeper")
  if not keeper.has_raft(main) then
    return nil
  end
  keeper.sync_raft(main, "python")
  return keeper.rafts[main].buffers.python
end

local function lsp_diagnostics(buf, row)
  local result = {}
  for _, d in ipairs(vim.diagnostic.get(buf, { lnum = row })) do
    local lsp = d.user_data and d.user_data.lsp
    if lsp then
      table.insert(result, lsp)
    end
  end
  return result
end

local function make_params(buf, row)
  local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
  return {
    textDocument = { uri = vim.uri_from_bufnr(buf) },
    range = {
      start = { line = row, character = 0 },
      ["end"] = { line = row, character = #line },
    },
    context = { diagnostics = lsp_diagnostics(buf, row), triggerKind = 1 },
  }
end

local function retarget(edit, from_uri, to_uri)
  if edit.changes and edit.changes[from_uri] then
    edit.changes[to_uri] = edit.changes[from_uri]
    edit.changes[from_uri] = nil
  end
  for _, change in ipairs(edit.documentChanges or {}) do
    if change.textDocument and change.textDocument.uri == from_uri then
      change.textDocument = { uri = to_uri, version = vim.NIL }
    end
  end
  return edit
end

local function apply(choice, main, buf)
  local client = vim.lsp.get_client_by_id(choice.client_id)
  local action = choice.action
  if not action.edit then
    vim.notify("Command-only code action is not supported here", vim.log.levels.WARN)
    return
  end
  local edit = retarget(action.edit, vim.uri_from_bufnr(buf), vim.uri_from_bufnr(main))
  vim.lsp.util.apply_workspace_edit(edit, client.offset_encoding)
end

local function resolve_and_apply(choice, main, buf)
  local client = vim.lsp.get_client_by_id(choice.client_id)
  local can_resolve = client and client:supports_method("codeAction/resolve")
  if choice.action.edit or not can_resolve then
    return apply(choice, main, buf)
  end
  client:request("codeAction/resolve", choice.action, function(err, resolved)
    if err or not resolved then
      return vim.notify("Code action resolve failed", vim.log.levels.ERROR)
    end
    apply({ client_id = choice.client_id, action = resolved }, main, buf)
  end, buf)
end

local function collect(results)
  local choices = {}
  for client_id, res in pairs(results) do
    for _, action in ipairs(res.result or {}) do
      table.insert(choices, { client_id = client_id, action = action })
    end
  end
  return choices
end

local function pick(choices, main, buf)
  if #choices == 0 then
    return vim.notify("No code actions available")
  end
  vim.ui.select(choices, {
    prompt = "Code actions:",
    format_item = function(choice)
      local client = vim.lsp.get_client_by_id(choice.client_id)
      return ("%s [%s]"):format(choice.action.title, client and client.name or "?")
    end,
  }, function(choice)
    if choice then
      resolve_and_apply(choice, main, buf)
    end
  end)
end

function M.run()
  local main = vim.api.nvim_get_current_buf()
  local buf = otter_buffer(main)
  if not buf then
    return vim.notify("otter is not active in this buffer", vim.log.levels.WARN)
  end
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  vim.lsp.buf_request_all(buf, "textDocument/codeAction", make_params(buf, row), function(results)
    pick(collect(results), main, buf)
  end)
end

return M
