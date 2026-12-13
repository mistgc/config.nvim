-- Fuzzy finding: Telescope (+ its plenary dependency).
return {
  { src = 'https://github.com/nvim-lua/plenary.nvim' },
  {
    src = 'https://github.com/nvim-telescope/telescope.nvim',
    config = function()
      local builtin = require('telescope.builtin')
      local map = require('util').map

      map('n', '<leader>ff', builtin.find_files, { desc = 'Telescope: find files' })
      map('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope: live grep' })
      map('n', '<leader>fb', builtin.buffers, { desc = 'Telescope: buffers' })
      map('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope: help tags' })
    end,
  },
}
