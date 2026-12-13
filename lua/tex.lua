-- =====================================================
-- LaTeX: VimTeX (latexmk) + zathura preview (SyncTeX)
-- =====================================================

-- Treat .tex as LaTeX (not plain TeX)
vim.g.tex_flavor = 'latex'

-- Compiler: latexmk with continuous compilation (rebuild on save).
-- Defaults are already: -verbose -file-line-error -synctex=1
-- -interaction=nonstopmode, engine from "%! TEX program = ..." directive.
vim.g.vimtex_compiler_method = 'latexmk'

-- Viewer: zathura. VimTeX starts it with --synctex-forward (forward search)
-- and -x/--synctex-editor-command wired back to this nvim instance
-- (inverse search: ctrl+left click in zathura jumps to the source line).
vim.g.vimtex_view_method = 'zathura'
vim.g.vimtex_view_forward_search_on_start = 1

-- Disable VimTeX's default mappings: they use <localleader> (which is also
-- "\" here) and would collide with gitsigns/trouble mappings such as
-- <leader>t* and <leader>c*. Explicit mappings are defined below instead.
vim.g.vimtex_mappings_enabled = 0

-- TeX input method (e.g. \alpha<Space> -> α), indenting, folding, conceal
vim.g.vimtex_imaps_enabled = 1
vim.g.vimtex_indent_enabled = 1
vim.g.vimtex_fold_enabled = 1

-- Compile errors go to the quickfix list
vim.g.vimtex_quickfix_mode = 1
vim.g.vimtex_quickfix_open_on_warning = 0

vim.g.vimtex_toc_config = {
  name = 'TOC',
  split_pos = 'vert left',
  show_help = 0,
  layers = { 'label', 'todo' },
}

local utils = require('utils')

utils.autocmd('FileType', {
  pattern = { 'tex', 'plaintex' },
  callback = function()
    local function map(lhs, plug, desc)
      vim.keymap.set('n', lhs, plug, { buffer = true, desc = 'LaTeX: ' .. desc })
    end

    map('<leader>ll', '<plug>(vimtex-compile)', 'Compile (latexmk, continuous)')
    map('<leader>lv', '<plug>(vimtex-view)', 'Preview / forward search (zathura)')
    map('<leader>lt', '<plug>(vimtex-toc-toggle)', 'Toggle table of contents')
    map('<leader>le', '<plug>(vimtex-errors)', 'Show errors (quickfix)')
    map('<leader>lo', '<plug>(vimtex-compile-output)', 'Show compiler output')
    map('<leader>lg', '<plug>(vimtex-status)', 'Compiler status')
    map('<leader>lk', '<plug>(vimtex-stop)', 'Stop compiler')
    map('<leader>lc', '<plug>(vimtex-clean)', 'Clean auxiliary files')
    map('<leader>lC', '<plug>(vimtex-clean-full)', 'Clean everything (incl. PDF)')
    map('<leader>lm', '<plug>(vimtex-imaps-list)', 'List TeX input maps')
    map('<leader>lr', '<plug>(vimtex-reload-state)', 'Reload VimTeX state')

    -- Start unfolded; show math/greek conceal (\alpha -> α) unless disabled.
    vim.opt_local.foldlevel = 99
    vim.opt_local.conceallevel = 2
  end,
})
