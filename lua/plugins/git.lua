-- Git: hunk signs/actions (gitsigns) and the diffview UI.
return {
  {
    src = 'https://github.com/sindrets/diffview.nvim',
    config = function()
      local actions = require('diffview.actions')

      -- diffview ships j/k/l mappings; disable them and use the Colemak ones.
      -- use_icons = false: this config uses mini.icons, not nvim-web-devicons,
      -- so diffview would warn on every open without it.
      require('diffview').setup({
        use_icons = false,
        keymaps = {
          file_panel = {
            ['j'] = false,
            ['k'] = false,
            ['l'] = false,
            { 'n', 'n', actions.next_entry, { desc = 'Next file entry' } },
            { 'n', 'e', actions.prev_entry, { desc = 'Previous file entry' } },
            { 'n', 'i', actions.select_entry, { desc = 'Open the diff for this entry' } },
            { 'n', 'l', actions.listing_style, { desc = "Toggle 'list' / 'tree' view" } },
          },
          file_history_panel = {
            ['j'] = false,
            ['k'] = false,
            ['l'] = false,
            { 'n', 'n', actions.next_entry, { desc = 'Next file entry' } },
            { 'n', 'e', actions.prev_entry, { desc = 'Previous file entry' } },
            { 'n', 'i', actions.select_entry, { desc = 'Open the diff for this entry' } },
          },
        },
      })
    end,
  },
  {
    src = 'https://github.com/lewis6991/gitsigns.nvim',
    config = function()
      require('gitsigns').setup({
        on_attach = function(bufnr)
          local gs = require('gitsigns')
          local map = require('util').map

          local function opts(desc)
            return { buffer = bufnr, desc = 'Git: ' .. desc }
          end

          map('n', '<leader>hs', gs.stage_hunk, opts('stage hunk'))
          map('n', '<leader>hr', gs.reset_hunk, opts('reset hunk'))
          map('n', '<leader>hS', gs.stage_buffer, opts('stage buffer'))
          map('n', '<leader>hu', gs.undo_stage_hunk, opts('undo stage hunk'))
          map('n', '<leader>hR', gs.reset_buffer, opts('reset buffer'))
          map('n', '<leader>hp', gs.preview_hunk, opts('preview hunk'))
          map('n', '<leader>td', gs.toggle_deleted, opts('toggle deleted lines'))

          map('v', '<leader>hs', function()
            gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
          end, opts('stage hunk (selection)'))
          map('v', '<leader>hr', function()
            gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
          end, opts('reset hunk (selection)'))

          map('n', '<leader>hb', function()
            gs.blame_line({ full = true })
          end, opts('blame line'))
          map('n', '<leader>tb', gs.toggle_current_line_blame, opts('toggle line blame'))
          map('n', '<leader>hd', gs.diffthis, opts('diff this'))
          map('n', '<leader>hD', function()
            gs.diffthis('~')
          end, opts('diff this against HEAD'))

          -- Text object: select the current hunk.
          map({ 'o', 'x' }, 'lh', ':<C-U>Gitsigns select_hunk<CR>', opts('select hunk'))
        end,
      })
    end,
  },
}
