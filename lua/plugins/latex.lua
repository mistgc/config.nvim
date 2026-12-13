-- LaTeX: VimTeX (latexmk, continuous) + zathura preview with SyncTeX.
-- texlab (LSP) is configured in lua/config/lsp.lua.
return {
  {
    src = 'https://github.com/lervag/vimtex',
    config = function()
      -- Treat .tex as LaTeX (not plain TeX).
      vim.g.tex_flavor = 'latex'

      -- Compiler: latexmk, rebuild on save. Engine comes from the
      -- "% !TEX program = ..." directive at the top of the document.
      vim.g.vimtex_compiler_method = 'latexmk'

      -- Viewer: zathura. VimTeX starts it with --synctex-forward (forward
      -- search) and wires ctrl+left click back to this instance (inverse
      -- search).
      vim.g.vimtex_view_method = 'zathura'
      vim.g.vimtex_view_forward_search_on_start = 1

      -- Disable VimTeX's default <localleader> mappings: they would collide
      -- with gitsigns/trouble (<leader>t*, <leader>c*). Explicit maps below.
      vim.g.vimtex_mappings_enabled = 0

      -- TeX input method (\alpha<Space> -> α), indenting, folding.
      vim.g.vimtex_imaps_enabled = 1
      vim.g.vimtex_indent_enabled = 1
      vim.g.vimtex_fold_enabled = 1

      -- Compile errors go to the quickfix list.
      vim.g.vimtex_quickfix_mode = 1
      vim.g.vimtex_quickfix_open_on_warning = 0

      vim.g.vimtex_toc_config = {
        name = 'TOC',
        split_pos = 'vert left',
        show_help = 0,
        layers = { 'label', 'todo' },
      }

      require('util').autocmd('FileType', {
        pattern = { 'tex', 'plaintex' },
        callback = function()
          local map = require('util').map
          local function tex(lhs, plug, desc)
            map('n', lhs, plug, { buffer = true, desc = 'LaTeX: ' .. desc })
          end

          tex('<leader>ll', '<plug>(vimtex-compile)', 'compile (latexmk, continuous)')
          tex('<leader>lv', '<plug>(vimtex-view)', 'preview / forward search (zathura)')
          tex('<leader>lt', '<plug>(vimtex-toc-toggle)', 'toggle table of contents')
          tex('<leader>le', '<plug>(vimtex-errors)', 'show errors (quickfix)')
          tex('<leader>lo', '<plug>(vimtex-compile-output)', 'show compiler output')
          tex('<leader>lg', '<plug>(vimtex-status)', 'compiler status')
          tex('<leader>lk', '<plug>(vimtex-stop)', 'stop compiler')
          tex('<leader>lc', '<plug>(vimtex-clean)', 'clean auxiliary files')
          tex('<leader>lC', '<plug>(vimtex-clean-full)', 'clean everything (incl. PDF)')
          tex('<leader>lm', '<plug>(vimtex-imaps-list)', 'list TeX input maps')
          tex('<leader>lr', '<plug>(vimtex-reload-state)', 'reload VimTeX state')

          -- Start unfolded; conceal math/greek (\alpha -> α).
          vim.opt_local.foldlevel = 99
          vim.opt_local.conceallevel = 2
        end,
      })
    end,
  },
}
