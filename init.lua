-- Neovim entry point. Keep it thin: it only wires modules together.
--
-- Layout
--   lua/config/   Neovim itself: options, core keymaps, autocmds, LSP
--   lua/plugins/  one file per topic; each returns plugin specs (see init.lua there)
--   lua/util/     small helpers shared by the modules above
--
-- Load order matters: leader keys -> core keymaps -> plugins -> LSP -> the rest.

vim.g.mapleader = '\\'
vim.g.maplocalleader = '\\'

require('config.options')
require('config.keymaps')
require('plugins').setup()
require('config.lsp')
require('config.autocmds')
