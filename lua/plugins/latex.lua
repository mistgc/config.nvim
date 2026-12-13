-- LaTeX: VimTeX (latexmk, continuous) + a SyncTeX-capable PDF viewer.
-- texlab (LSP) is configured in lua/config/lsp.lua.
--
-- PDF <-> source sync works in both directions, through SyncTeX, on every
-- platform. The viewer is picked at startup, best first:
--
--   1. sioyek       Linux, macOS, Windows (recommended)
--   2. zathura      unix
--   3. SumatraPDF   Windows
--
--   source -> PDF   <leader>lv   the viewer is started with the cursor position
--                                (sioyek: --forward-search-file/-line).
--   PDF -> source   click        the viewer runs a throwaway
--                                `nvim --headless -c VimtexInverseSearch L file`,
--                                which forwards the position over RPC to this
--                                instance (cache of live servers:
--                                ~/.cache/vimtex/nvim_servernames.log, refreshed
--                                by VimTeX on every tex buffer).
--
-- Both directions are jumps; no viewer scrolls the PDF live while you type.

local is_windows = vim.fn.has('win32') == 1

---@param names string[]
---@return string|nil
local function first_executable(names)
  for _, name in ipairs(names) do
    if vim.fn.executable(name) == 1 then
      return name
    end
  end
end

---SumatraPDF executable for VimTeX's general viewer (Windows fallback).
---
---Looked up on PATH first (the upstream recipe: install for all users), then in
---the usual per-user/machine install directories. The command is built as a
---shell string, so a path containing spaces is returned in its 8.3 short form.
---@return string|nil
local function find_sumatrapdf()
  local on_path = first_executable({ 'SumatraPDF.exe', 'SumatraPDF' })
  if on_path then
    return on_path
  end

  local dirs = { vim.env.LOCALAPPDATA, vim.env.ProgramFiles, vim.env['ProgramFiles(x86)'] }
  for _, dir in ipairs(dirs) do
    if dir and dir ~= '' then
      local exe = dir .. '\\SumatraPDF\\SumatraPDF.exe'
      if vim.fn.executable(exe) == 1 then
        -- VimTeX builds the viewer as a shell string and splits it on
        -- whitespace, so a path with spaces only works as its 8.3 short name.
        local short = vim.fn.fnamemodify(exe, ':8')
        if not short:find(' ', 1, true) then
          return short
        end
      end
    end
  end
end

---Viewer to use: sioyek everywhere, then the platform default.
---@return { method: string, exe: string|nil, options: string|nil }|nil
local function pick_viewer()
  local sioyek = first_executable(is_windows and { 'sioyek.exe', 'sioyek' } or { 'sioyek' })
  if sioyek then
    return { method = 'sioyek', exe = sioyek }
  end

  if is_windows then
    local sumatra = find_sumatrapdf()
    if sumatra then
      return {
        method = 'general',
        exe = sumatra,
        options = '-reuse-instance -forward-search @tex @line @pdf',
      }
    end
    return nil
  end

  if vim.fn.executable('zathura') == 1 then
    return { method = 'zathura' }
  end
end

return {
  {
    src = 'https://github.com/lervag/vimtex',
    config = function()
      local map = require('util').map

      -- Treat .tex as LaTeX (not plain TeX).
      vim.g.tex_flavor = 'latex'

      -- Inverse search is only possible if this instance is reachable over
      -- RPC: the viewer's click spawns a throwaway `nvim --headless` that just
      -- forwards the position. Neovim 0.12 starts a server by itself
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

      -- Viewer. sioyek is the default on every platform: VimTeX starts it with
      -- --forward-search-file/-line and --inverse-search, so both directions
      -- work without touching sioyek's own config. In sioyek, F4 toggles
      -- synctex mode and right click is the inverse search; add
      -- `startup_commands toggle_synctex` to prefs_user.config to have it on
      -- from the start (sioyek 2.0 has no `turn_on_synctex`).
      -- `should_launch_new_window 0` (default) makes every
      -- <leader>lv reuse the running instance.
      --
      -- Fallbacks when sioyek is missing: zathura (unix), SumatraPDF (Windows).
      local viewer = pick_viewer()
      if viewer and viewer.method == 'sioyek' then
        vim.g.vimtex_view_method = 'sioyek'
        vim.g.vimtex_view_sioyek_exe = viewer.exe
      elseif viewer and viewer.method == 'general' then
        vim.g.vimtex_view_method = 'general'
        vim.g.vimtex_view_general_viewer = viewer.exe
        vim.g.vimtex_view_general_options = viewer.options
      elseif viewer then
        vim.g.vimtex_view_method = 'zathura'
        vim.g.vimtex_view_zathura_use_synctex = 1
      else
        require('util').warn(
          'no PDF viewer found: install sioyek (recommended, all platforms), '
            .. 'or zathura (unix) / SumatraPDF (Windows)',
          'LaTeX viewer'
        )
      end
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
          tex('<leader>lv', '<plug>(vimtex-view)', 'preview / forward search to cursor')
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
