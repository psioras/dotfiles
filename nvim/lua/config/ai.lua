local M = {}

---Build an AI CLI command, falling back to a login shell only for WSL GUI sessions
---that did not inherit the interactive shell's PATH.
---@param executable string
---@param ... string
---@return string[]
function M.command(executable, ...)
  local command = { executable, ... }

  if vim.fn.has("wsl") == 0 or vim.fn.executable(executable) == 1 then
    return command
  end

  local zsh = vim.fn.exepath("zsh")
  if zsh == "" then
    return command
  end

  local escaped = vim.tbl_map(vim.fn.shellescape, command)
  return { zsh, "-lic", "exec " .. table.concat(escaped, " ") }
end

return M
