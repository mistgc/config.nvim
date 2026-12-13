-- Core keymaps. Nothing here depends on a plugin: plugin-owned keys live next
-- to the plugin in lua/plugins/.
local map = require('util').map

-- Colemak: the right hand does j/k/l/e/n/i, so the motions follow it.
map('', 'n', 'j')
map('', 'e', 'k')
map('', 'i', 'l', { nowait = true })
map('', 'j', 'e')
map('', 'k', 'n')
map('', 'l', 'i', { nowait = true })

-- Same idea for the shifted variants.
map('', 'K', 'N')
map('', 'L', 'I')
map('', 'H', '0')
map('', 'I', '$')
map('', 'N', '5j')
map('', 'E', '5k')

-- Windows: <c-w> h/n/e/i follow the Colemak arrows.
map('n', '<c-w>h', '<c-w>h')
map('n', '<c-w>n', '<c-w>j')
map('n', '<c-w>e', '<c-w>k')
map('n', '<c-w>i', '<c-w>l')

map('n', '<M-h>', '<c-w>h')
map('n', '<M-n>', '<c-w>j')
map('n', '<M-e>', '<c-w>k')
map('n', '<M-i>', '<c-w>l')
map('n', '<M-w>', '<c-w>w')
map('n', '<M-x>', '<c-w>x')

-- Clipboard --------------------------------------------------------
map('v', 'Y', '"+y')
map('n', 'P', '"+p')

-- Misc -------------------------------------------------------------
map('n', '+', '@q')
map('n', '<space>', 'viw')
map('n', '<backspace>', '<cmd>noh<cr>')
map('n', '<C-a>', 'gg<s-v>G')
map('t', '<ESC>', '<c-\\><c-n>', { desc = 'Exit terminal mode' })

-- File helpers -----------------------------------------------------
map('n', '<leader>yp', function()
  local path = vim.fn.expand('%:p')
  vim.fn.setreg('+', path)
  vim.notify('Copied: ' .. path, vim.log.levels.INFO, { title = 'yank path' })
end, { desc = 'Yank absolute path of current file' })

map('v', '<leader>ft', function()
  require('util.md').format_table()
end, { desc = 'Format markdown table' })
