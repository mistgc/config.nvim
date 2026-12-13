-- Editor options, grouped by area so entries stay easy to find.
local opt = vim.opt

-- UI ---------------------------------------------------------------
opt.number = true
opt.relativenumber = true
opt.signcolumn = 'yes:1'
opt.showmode = false
opt.wrap = false
opt.scrolloff = 4
opt.sidescrolloff = 8
opt.mouse = 'a'
opt.termguicolors = true
opt.background = 'dark'
opt.listchars = { tab = '▸ ', trail = '·', precedes = '←', extends = '→' }

-- Editing ----------------------------------------------------------
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true
opt.swapfile = false
opt.autoread = true
opt.confirm = true
opt.exrc = true

-- Search -----------------------------------------------------------
opt.ignorecase = true
opt.wildmenu = true
opt.grepprg = 'rg --vimgrep --no-messages --smart-case'

-- Spelling ---------------------------------------------------------
opt.spell = true
opt.spelllang = { 'en', 'cjk' }

-- Shell ------------------------------------------------------------
-- Picks the best available shell for the current platform (see lua/util/init.lua).
require('util').setup_shell()
