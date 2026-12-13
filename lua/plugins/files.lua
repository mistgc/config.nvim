-- Directory editing (oil) and the nvim-tree sidebar.
return {
  {
    src = 'https://github.com/stevearc/oil.nvim',
    config = function()
      require('oil').setup({
        columns = { 'icon', 'permissions', 'size', 'mtime' },
      })

      require('util').map('n', '-', '<cmd>Oil<cr>', { desc = 'Oil: open file explorer' })
    end,
  },
  {
    src = 'https://github.com/nvim-tree/nvim-tree.lua',
    config = function()
      require('nvim-tree').setup({
        on_attach = function(bufnr)
          local api = require('nvim-tree.api')
          api.config.mappings.default_on_attach(bufnr)

          -- Drop the default mappings that collide with Colemak navigation
          -- ('e'/'i' would shadow k/l) and with this config's <C-e>/<Tab>.
          for _, lhs in ipairs({ 'e', 'E', 'F', 'f', '<c-e>', '<Tab>' }) do
            pcall(vim.keymap.del, 'n', lhs, { buffer = bufnr })
          end
        end,
        disable_netrw = true,
        hijack_netrw = true,
        open_on_tab = false,
        hijack_cursor = true,
        hijack_unnamed_buffer_when_opening = false,
        update_cwd = true,
        update_focused_file = {
          enable = true,
          update_cwd = false,
        },
        view = {
          adaptive_size = false,
          side = 'left',
          width = 25,
        },
        git = {
          enable = false,
          ignore = true,
        },
        filesystem_watchers = {
          enable = true,
        },
        actions = {
          open_file = {
            resize_window = true,
          },
        },
        renderer = {
          root_folder_label = false,
          highlight_git = false,
          highlight_opened_files = 'none',
          indent_markers = { enable = false },
          icons = {
            show = {
              file = true,
              folder = true,
              folder_arrow = true,
              git = false,
            },
            glyphs = {
              default = '',
              symlink = '',
              folder = {
                default = '',
                empty = '',
                empty_open = '',
                open = '',
                symlink = '',
                symlink_open = '',
                arrow_open = '',
                arrow_closed = '',
              },
              git = {
                unstaged = '✗',
                staged = '✓',
                unmerged = '',
                renamed = '➜',
                untracked = '★',
                deleted = '',
                ignored = '◌',
              },
            },
          },
        },
      })

      require('util').map('n', '<c-e>', '<cmd>NvimTreeToggle<cr>', { desc = 'nvim-tree: toggle' })
    end,
  },
}
