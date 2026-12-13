-- LSP: which servers run and how they behave.
--
--   server settings -> `servers` below
--   buffer keymaps  -> lua/config/lsp/keymaps.lua
--   plugin specs    -> lua/plugins/lsp.lua
--
-- Adding a server: add an entry to `servers` (only when it needs settings),
-- then list its name in `enabled`.

local servers = {
  -- Lua: this configuration itself.
  lua_ls = {
    settings = {
      Lua = {
        diagnostics = { globals = { 'vim' } },
        telemetry = { enable = false },
      },
    },
  },

  -- TeX/LaTeX: texlab only completes, checks and jumps; VimTeX runs latexmk.
  texlab = {
    settings = {
      texlab = {
        auxDirectory = '.',
        build = {
          executable = 'latexmk',
          args = { '-pdf', '-interaction=nonstopmode', '-synctex=1', '%f' },
          onSave = false,
          forwardSearchAfter = false,
        },
        chktex = { onEdit = false, onOpenAndSave = false },
        diagnosticsDelay = 300,
        latexFormatter = 'latexindent',
        latexindent = { modifyLineBreaks = false },
      },
    },
  },
}

-- Servers with the default settings are only listed here.
local enabled = { 'lua_ls', 'clangd', 'pyright', 'rust_analyzer', 'texlab' }

for name, config in pairs(servers) do
  vim.lsp.config(name, config)
end

vim.lsp.enable(enabled)

-- Diagnostics look, set once before the first server attaches.
vim.diagnostic.config({
  virtual_text = { spacing = 4, prefix = '●' },
  float = { severity_sort = true },
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '●',
      [vim.diagnostic.severity.WARN] = '●',
      [vim.diagnostic.severity.INFO] = '●',
      [vim.diagnostic.severity.HINT] = '●',
    },
  },
})

local group = vim.api.nvim_create_augroup('user-lsp', { clear = true })

vim.api.nvim_create_autocmd('LspAttach', {
  group = group,
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)

    require('config.lsp.keymaps').apply(client, event.buf)

    -- Highlight other occurrences of the word under the cursor.
    if client and client:supports_method('textDocument/documentHighlight') then
      local highlight = 'user-lsp-highlight-' .. event.buf
      vim.api.nvim_create_augroup(highlight, { clear = true })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        group = highlight,
        buffer = event.buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        group = highlight,
        buffer = event.buf,
        callback = vim.lsp.buf.clear_references,
      })
    end
  end,
})

vim.api.nvim_create_autocmd('LspDetach', {
  group = group,
  callback = function(event)
    vim.lsp.buf.clear_references()
    vim.api.nvim_create_augroup('user-lsp-highlight-' .. event.buf, { clear = true })
  end,
})
