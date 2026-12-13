-- sshdev.nvim: edit remote files over ssh with a local Neovim copy.
return {
  {
    src = 'https://github.com/mistgc/sshdev.nvim',
    config = function()
      require('sshdev').setup({
        download_mirror = 'https://gh-proxy.org/https://github.com/neovim/neovim/releases/download',
      })
    end,
  },
}
