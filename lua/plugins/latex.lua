-- LaTeX: VimTeX (latexmk, continuous) + zathura preview with SyncTeX.
-- texlab (LSP) is configured in lua/config/lsp.lua.
--
-- PDF <-> source sync works in both directions, through SyncTeX:
--
--   source -> PDF   <leader>lv   vimtex runs `zathura --synctex-forward L:C:file`
--                                on the running viewer (or starts it).
--   PDF -> source   ctrl+click   zathura runs the `-x` command vimtex gave it:
--                                `nvim --headless -c VimtexInverseSearch ...`.
--                                That throwaway nvim reads the cache of live
--                                servers (~/.cache/vimtex/nvim_servernames.log,
--                                refreshed by vimtex on every tex buffer) and
--                                forwards the position over RPC to each of them,
--                                so the cursor lands in the right window here.
--
-- Both directions are jumps; zathura has no continuous scroll sync, so the
-- PDF does not follow the cursor while you type (see README).
return {
  {
    src = 'https://github.com/lervag/vimtex',
    config = function()
      local map = require('util').map

      -- Treat .tex as LaTeX (not plain TeX).
      vim.g.tex_flavor = 'latex'

      -- Inverse search is only possible if this instance is reachable over
      -- RPC: zathura's ctrl+click spawns a throwaway `nvim --headless` that
      -- just forwards the position. Neovim 0.12 starts a server by itself
      -- (v:servername is set), older builds need an explicit push.
      if vim.v.servername == '' then
        pcall(vim.fn.serverstart)
      end

      -- Compiler: latexmk, continuous (-pvc): it watches the document and
      -- rebuilds on every save. -synctex=1 writes the .synctex.gz file that
      -- both sync directions read, so keep it. The engine comes from the
      -- "% !TEX program = ..." directive at the top of the document.
      vim.g.vimtex_compiler_method = 'latexmk'
      vim.g.vimtex_compiler_latexmk = {
        continuous = 1,
        options = {
          '-verbose',
          '-file-line-error',
          '-synctex=1',
          '-interaction=nonstopmode',
        },
      }

      -- Viewer: zathura, with SyncTeX enabled. VimTeX starts it with
      -- --synctex-forward (forward search) and -x (inverse search).
      -- libsynctex must be linked into zathura; vimtex warns otherwise
      -- (Arch: zathura + zathura-pdf-mupdf).
      vim.g.vimtex_view_method = 'zathura'
      vim.g.vimtex_view_zathura_use_synctex = 1
      vim.g.vimtex_view_automatic = 1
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
          local function tex(lhs, plug, desc)
            map('n', lhs, plug, { buffer = true, desc = 'LaTeX: ' .. desc })
          end

          tex('<leader>ll', '<plug>(vimtex-compile)', 'compile (latexmk, continuous)')
          tex('<leader>lv', '<plug>(vimtex-view)', 'preview / forward search to cursor (zathura)')
          tex('<leader>lt', '<plug>(vimtex-toc-toggle)', 'toggle table of contents')
          tex('<leader>lj', '<plug>(vimtex-toggle-main)', 'set/unset this file as main document')
          tex('<leader>le', '<plug>(vimtex-errors)', 'show errors (quickfix)')
          tex('<leader>lo', '<plug>(vimtex-compile-output)', 'show compiler output')
          tex('<leader>lg', '<plug>(vimtex-status)', 'compiler status')
          tex('<leader>li', ':VimtexInfo<cr>', 'project info (compiler, viewer, sync)')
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
