-- Autocommands that do not belong to a specific plugin.
local autocmd = require('util').autocmd

-- Jump back to the last known cursor position of the file.
autocmd('BufReadPost', {
  pattern = '*',
  callback = function()
    local last = vim.fn.line([['"]])
    if last > 1 and last <= vim.fn.line('$') then
      vim.cmd([[normal! g']])
    end
  end,
})
