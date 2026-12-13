-- Look and feel: colorscheme, icons, statusline, tabline, notifications,
-- keymap discovery.
return {
  {
    src = 'https://github.com/catppuccin/nvim',
    name = 'catppuccin',
    -- Load the colorscheme before anything that reads highlight groups.
    priority = 10,
    config = function()
      vim.cmd.colorscheme('catppuccin-mocha')
    end,
  },
  {
    src = 'https://github.com/echasnovski/mini.icons',
    -- Icons must be set up before the file explorers render.
    priority = 20,
    config = function()
      require('mini.icons').setup()
    end,
  },
  {
    src = 'https://github.com/nvim-lualine/lualine.nvim',
    config = function()
      require('lualine').setup({
        sections = {
          lualine_c = { { 'filename', path = 1 } },
        },
      })
    end,
  },
  {
    src = 'https://github.com/akinsho/bufferline.nvim',
    config = function()
      require('bufferline').setup({
        options = {
          show_buffer_icons = true,
          show_buffer_close_icons = false,
          show_close_icons = false,
          separator_style = 'thin',
          diagnostics = 'nvim_lsp',
          always_show_bufferline = false,
        },
      })
    end,
  },
  {
    src = 'https://github.com/j-hui/fidget.nvim',
    config = function()
      require('fidget').setup()
    end,
  },
  {
    src = 'https://github.com/folke/which-key.nvim',
    config = function()
      require('which-key').setup({ preset = 'modern', delay = 500 })

      -- Human readable labels for the leader groups used across the config.
      require('which-key').add({
        { '<leader>f', group = 'find' },
        { '<leader>c', group = 'code' },
        { '<leader>l', group = 'lsp / latex' },
        { '<leader>x', group = 'diagnostics' },
        { '<leader>h', group = 'git hunk' },
        { '<leader>t', group = 'toggle' },
        { '<leader>y', group = 'yank' },
      })

      require('util').map('', '<leader>?', function()
        require('which-key').show({ global = false })
      end, { desc = 'Buffer local keymaps' })
    end,
  },
}
