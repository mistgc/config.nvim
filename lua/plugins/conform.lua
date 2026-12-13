-- Formatting: conform.nvim (LSP fallback keeps it useful for every language).
return {
  {
    src = 'https://github.com/stevearc/conform.nvim',
    config = function()
      require('conform').setup({
        formatters_by_ft = {
          python = { 'black' },
        },
      })

      require('util').map('', '<leader>cf', function()
        require('conform').format({ async = true, lsp_fallback = true })
      end, { desc = 'Format buffer' })
    end,
  },
}
