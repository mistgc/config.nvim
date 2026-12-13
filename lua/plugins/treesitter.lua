-- Treesitter: parsers and highlighting.
return {
  {
    src = 'https://github.com/nvim-treesitter/nvim-treesitter',
    config = function()
      local treesitter = require('nvim-treesitter')

      treesitter.setup({ install_dir = vim.fn.stdpath('data') .. '/site' })
      treesitter.install({ 'cpp', 'rust', 'python', 'toml', 'json', 'yaml' })

      -- Highlight the filetypes worth highlighting, but keep huge files snappy.
      require('util').autocmd('FileType', {
        pattern = { 'rust', 'python', 'c', 'cpp', 'lua', 'markdown' },
        callback = function()
          local max_size = 512 * 1024
          local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(0))
          if ok and stats and stats.size < max_size then
            -- Do NOT set 'indentexpr' here: nvim-treesitter's indent module is
            -- unmaintained and would override the builtin 'cindent'.
            vim.treesitter.start()
          end
        end,
      })
    end,
  },
}
