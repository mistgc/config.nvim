---Small helpers shared by lua/config and lua/plugins.
local M = {}

-- Notifications ----------------------------------------------------
---@param msg string
---@param level integer|nil vim.log.levels.*
---@param title string|nil
function M.notify(msg, level, title)
  vim.notify(msg, level or vim.log.levels.INFO, { title = title })
end

function M.info(msg, title)
  M.notify(msg, vim.log.levels.INFO, title)
end

function M.warn(msg, title)
  M.notify(msg, vim.log.levels.WARN, title)
end

function M.error(msg, title)
  M.notify(msg, vim.log.levels.ERROR, title)
end

-- Autocommands -----------------------------------------------------
---@param event string|string[]
---@param opts vim.api.keyset.create_autocmd
---@return integer
function M.autocmd(event, opts)
  return vim.api.nvim_create_autocmd(event, opts)
end

-- Keymaps ----------------------------------------------------------
---Set a keymap with the defaults this config always wants (noremap + silent).
---@param mode string|string[]
---@param lhs string
---@param rhs string|function
---@param opts table|nil
function M.map(mode, lhs, rhs, opts)
  vim.keymap.set(mode, lhs, rhs, vim.tbl_extend('force', { noremap = true, silent = true }, opts or {}))
end

-- Tables -----------------------------------------------------------
---@param base table
---@param extra table
---@return table
function M.table_extend(base, extra)
  return vim.tbl_extend('force', base, extra)
end

-- Environment ------------------------------------------------------
---@return boolean
function M.is_vscode()
  return vim.g.vscode ~= nil
end

-- Shell ------------------------------------------------------------
---Point 'shell' at something that actually exists on this machine.
function M.setup_shell()
  local function has(cmd)
    return vim.fn.executable(cmd) == 1
  end

  if vim.fn.has('win32') == 1 then
    for _, sh in ipairs({ 'pwsh.exe', 'pwsh', 'powershell.exe', 'powershell' }) do
      if has(sh) then
        vim.o.shell = sh
        vim.o.shellcmdflag = '-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command'
        vim.o.shellquote = ''
        vim.o.shellxquote = ''
        return
      end
    end
    return
  end

  for _, sh in ipairs({ 'fish', 'zsh', 'bash' }) do
    if has(sh) then
      vim.o.shell = sh
      return
    end
  end
end

return M
