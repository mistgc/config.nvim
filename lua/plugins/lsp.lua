-- LSP tooling. The servers themselves are configured in lua/config/lsp.lua.
return {
  -- Provides the server definitions used by `vim.lsp.enable()`.
  { src = 'https://github.com/neovim/nvim-lspconfig' },
  {
    src = 'https://github.com/williamboman/mason.nvim',
    config = function()
      require('mason').setup({
        ui = { keymaps = { install_package = 'l' } },
      })
    end,
  },
  {
    src = 'https://github.com/mason-org/mason-lspconfig.nvim',
    config = function()
      -- NOTE: mason-lspconfig >= 2 enables every *installed* server by itself
      -- (`automatic_enable`); the explicit list in lua/config/lsp.lua only
      -- covers the servers that need settings.
      require('mason-lspconfig').setup()
    end,
  },
}
