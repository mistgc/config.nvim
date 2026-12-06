vim.keymap.set('', 'n', 'j', { noremap = true, silent = true })
vim.keymap.set('', 'e', 'k', { noremap = true, silent = true })
vim.keymap.set('', 'i', 'l', { noremap = true, silent = true, nowait = true })
vim.keymap.set('', 'j', 'e', { noremap = true, silent = true })
vim.keymap.set('', 'k', 'n', { noremap = true, silent = true })
vim.keymap.set('', 'l', 'i', { noremap = true, silent = true, nowait = true })

vim.keymap.set('', 'K', 'N', { noremap = true, silent = true })
vim.keymap.set('', 'L', 'I', { noremap = true, silent = true })
vim.keymap.set('', 'H', '0', { noremap = true, silent = true })
vim.keymap.set('', 'I', '$', { noremap = true, silent = true })
vim.keymap.set('', 'N', '5j', { noremap = true, silent = true })
vim.keymap.set('', 'E', '5k', { noremap = true, silent = true })

vim.keymap.set('v', 'Y', '"+y', { noremap = true, silent = true })
vim.keymap.set('n', 'P', '"+p', { noremap = true, silent = true })

vim.keymap.set('n', '<c-w>h', '<c-w>h', { noremap = true, silent = true })
vim.keymap.set('n', '<c-w>n', '<c-w>j', { noremap = true, silent = true })
vim.keymap.set('n', '<c-w>e', '<c-w>k', { noremap = true, silent = true })
vim.keymap.set('n', '<c-w>i', '<c-w>l', { noremap = true, silent = true })

vim.keymap.set('n', '<M-h>', '<c-w>h', { noremap = true, silent = true })
vim.keymap.set('n', '<M-n>', '<c-w>j', { noremap = true, silent = true })
vim.keymap.set('n', '<M-e>', '<c-w>k', { noremap = true, silent = true })
vim.keymap.set('n', '<M-i>', '<c-w>l', { noremap = true, silent = true })
vim.keymap.set('n', '<M-w>', '<c-w>w', { noremap = true, silent = true })
vim.keymap.set('n', '<M-x>', '<c-w>x', { noremap = true, silent = true })

vim.keymap.set('n', '+', '@q', { noremap = true, silent = true })
vim.keymap.set('n', '<space>', 'viw', { noremap = true, silent = true })
vim.keymap.set('n', '<backspace>', '<cmd>noh<cr>', { noremap = true, silent = true })
vim.keymap.set('n', '<C-a>', 'gg<s-v>G', { noremap = true, silent = true })
vim.keymap.set('n', '-', '<cmd>Oil<cr>', { noremap = true, silent = true })

vim.keymap.set('t', '<ESC>', '<c-\\><c-n>', { noremap = true, silent = true, desc = 'exit terminal' })

vim.keymap.set('n', '<c-e>', '<cmd>NvimTreeToggle<cr>', { noremap = true, silent = true, desc = 'nvim-tree Toggle' })

vim.keymap.set('v', '<leader>ft', function()
  require('utils').fmt_md_table()
end, { noremap = true, silent = true, desc = 'Format table in markdown file' })

vim.keymap.set('n', '<leader>yp', function()
  vim.fn.setreg('+', vim.fn.expand('%:p'))
  print('Copy: ' .. vim.fn.expand('%:p'))
end, { desc = 'Copy absolute path of current file' })
