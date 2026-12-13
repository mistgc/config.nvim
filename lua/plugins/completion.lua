-- Completion: blink.cmp with the Rust fuzzy matcher, plus snippet sources.
return {
  { src = 'https://github.com/rafamadriz/friendly-snippets' },
  {
    src = 'https://github.com/saghen/blink.cmp',
    version = vim.version.range('1.*'),
    config = function()
      -- VSCode already provides completion; do not fight it.
      if require('util').is_vscode() then
        return
      end

      require('blink.cmp').setup({
        fuzzy = { implementation = 'prefer_rust_with_warning' },
        keymap = { preset = 'super-tab' },
        appearance = {
          use_nvim_cmp_as_default = true,
          nerd_font_variant = 'mono',
        },
        sources = {
          default = { 'lsp', 'path', 'snippets', 'buffer' },
        },
      })
    end,
  },
}
