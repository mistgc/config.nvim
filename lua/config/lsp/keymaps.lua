---Buffer-local LSP keymaps, applied from the `LspAttach` autocmd
---(see lua/config/lsp.lua).
local M = {}

local map = require('util').map

-- Diagnostics are shown by default; this flips the whole editor at once.
local function toggle_diagnostics()
  local hidden = not vim.g.diagnostics_hidden
  vim.g.diagnostics_hidden = hidden
  vim.diagnostic.config({
    underline = not hidden,
    virtual_text = not hidden,
    signs = not hidden,
    update_in_insert = not hidden,
  })
end

---@param client vim.lsp.Client|nil
---@param bufnr integer
function M.apply(client, bufnr)
  map('n', 'gh', vim.lsp.buf.hover, { buffer = bufnr, desc = 'LSP: hover' })
  map('n', 'gd', vim.lsp.buf.definition, { buffer = bufnr, desc = 'LSP: goto definition' })
  map('n', 'gD', vim.lsp.buf.declaration, { buffer = bufnr, desc = 'LSP: goto declaration' })

  map('n', '<leader>ld', function()
    vim.diagnostic.open_float({ source = true })
  end, { buffer = bufnr, desc = 'LSP: diagnostics under cursor' })

  -- NOTE: gitsigns owns <leader>td, so the global diagnostics toggle is <leader>lD.
  map('n', '<leader>lD', toggle_diagnostics, { buffer = bufnr, desc = 'LSP: toggle diagnostics' })

  if client and client:supports_method('textDocument/inlayHint') then
    map('n', '<leader>th', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }))
    end, { buffer = bufnr, desc = 'LSP: toggle inlay hints' })
  end
end

return M
