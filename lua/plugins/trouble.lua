-- Diagnostics / symbols / quickfix lists.
return {
  {
    src = 'https://github.com/folke/trouble.nvim',
    config = function()
      require('trouble').setup()

      local map = require('util').map
      map('', '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', { desc = 'Trouble: diagnostics' })
      map('', '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', {
        desc = 'Trouble: buffer diagnostics',
      })
      map('', '<leader>xL', '<cmd>Trouble loclist toggle<cr>', { desc = 'Trouble: location list' })
      map('', '<leader>xQ', '<cmd>Trouble qflist toggle<cr>', { desc = 'Trouble: quickfix list' })
      map('', '<leader>cs', '<cmd>Trouble symbols toggle focus=false<cr>', { desc = 'Trouble: symbols' })
      map('', '<leader>cl', '<cmd>Trouble lsp toggle focus=false win.position=right<cr>', {
        desc = 'Trouble: LSP definitions/references',
      })
    end,
  },
}
