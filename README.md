# Neovim Configuration

A small, dependency-light Neovim configuration built on Neovim's **native plugin
manager** (`vim.pack`, Neovim 0.12+) with a Colemak keymap layout.

No lazy.nvim, no bootstrap step: `init.lua` is the whole entry point.

## Requirements

- **Neovim 0.12+** (`vim.pack.add()`, `vim.lsp.config()`, `vim.lsp.enable()`)
- `git` (used by `vim.pack`)
- `rg` (for `'grepprg'`)
- Rust, only for blink.cmp's fuzzy matcher (`cargo build --release` inside the
  plugin directory; it works without it and warns instead)
- tree-sitter-cli, only to compile missing parsers
- LaTeX: TeX Live (`latexmk`, `synctex`) and `zathura`
  (Arch: `texlive` + `zathura` + `zathura-pdf-mupdf`)

## Layout

```
init.lua                 -- entry point: leader keys + explicit load order
lua/
├── config/              -- Neovim itself (no plugin specs here)
│   ├── options.lua      -- vim options, grouped by area
│   ├── keymaps.lua      -- core keymaps (Colemak), no plugin dependencies
│   ├── autocmds.lua     -- autocommands that don't belong to a plugin
│   ├── lsp.lua          -- which LSP servers run + diagnostics + LspAttach
│   └── lsp/keymaps.lua  -- buffer-local LSP keymaps
├── plugins/             -- one file per topic; each returns plugin specs
│   ├── init.lua         -- the loader (vim.pack.add + ordered setup)
│   ├── ui.lua           -- catppuccin, mini.icons, lualine, bufferline, fidget, which-key
│   ├── telescope.lua    -- telescope (+ plenary)
│   ├── files.lua        -- oil, nvim-tree
│   ├── git.lua          -- gitsigns, diffview
│   ├── completion.lua   -- blink.cmp, friendly-snippets
│   ├── treesitter.lua   -- nvim-treesitter + parsers
│   ├── lsp.lua          -- nvim-lspconfig, mason, mason-lspconfig
│   ├── conform.lua      -- formatting
│   ├── trouble.lua      -- diagnostics/symbols/quickfix lists
│   ├── latex.lua        -- vimtex (latexmk + zathura + SyncTeX)
│   └── ssh.lua          -- sshdev.nvim
└── util/
    ├── init.lua         -- notify/autocmd/map/shell helpers
    └── md.lua           -- markdown table formatting
```

Load order in `init.lua` is intentional and explicit:
`options` → `keymaps` → `plugins` → `lsp` → `autocmds`.

## Maintaining it

### Add or change a plugin

Open the topic file in `lua/plugins/` and add/extend a spec:

```lua
return {
  {
    src = 'https://github.com/owner/plugin',
    name = 'plugin',                 -- optional: install directory name
    version = vim.version.range('1.*'), -- optional: branch, tag or version range
    priority = 50,                   -- optional: config() order, lower first
    enabled = function() ... end,     -- optional: skip the plugin
    config = function()              -- optional: runs after all plugins are loaded
      require('plugin').setup({})
      require('util').map('n', '<leader>pp', '<cmd>PluginCommand<cr>', { desc = 'Plugin: do a thing' })
    end,
  },
}
```

Rules the loader relies on:

- one topic per file, file names are picked up automatically (no registration);
- files starting with `_` are ignored;
- spec files run **before** plugins are on `'runtimepath'`, so keep them
  side-effect free and `require()` plugin modules inside `config()`.

`priority` only controls the order in which `config()` functions run. The
colorscheme (10) and mini.icons (20) go first so everything else can use them.

Debugging: `:lua vim.print(require('plugins').collect())` shows which specs were
picked up and in which file they live.

### Add a keymap

- core behaviour → `lua/config/keymaps.lua`
- LSP → `lua/config/lsp/keymaps.lua`
- plugin-specific → the plugin's `config()` in `lua/plugins/<topic>.lua`
- LaTeX buffer keys → `lua/plugins/latex.lua` (`FileType tex` autocmd)

Always use `require('util').map(mode, lhs, rhs, opts)`: it sets `noremap` +
`silent` for you and takes a `desc` for which-key.

### Add an LSP server

```lua
-- lua/config/lsp.lua
local servers = {
  my_server = { settings = { ... } }, -- only if it needs settings
}
local enabled = { 'lua_ls', 'clangd', 'pyright', 'rust_analyzer', 'texlab', 'my_server' }
```

`mason.nvim` + `mason-lspconfig` install and auto-enable servers; use
`:Mason` to add a language server binary.

## Keymaps

### Colemak layout

The right hand does `j k l e n i`, so motions follow it:

| Key | Becomes | Key | Becomes |
| --- | --- | --- | --- |
| `n` | `j` (down) | `j` | `e` (end of word) |
| `e` | `k` (up) | `k` | `n` (next search) |
| `i` | `l` (right) | `l` | `i` (insert) |
| `N` | `5j` | `K` | `N` |
| `E` | `5k` | `L` | `I` |
| `H` | `0` | `I` | `$` |

Windows use the same letters: `<M-h> <M-n> <M-e> <M-i>` (and `<M-w>`, `<M-x>`).

### Leader keys

`<leader>` and `<localleader>` are both `\`.

| Key | Action |
| --- | --- |
| `-` | oil file explorer (directory editing) |
| `<C-e>` | nvim-tree sidebar |
| `<M-...>` | window navigation |
| `<space>` | select inner word |
| `+` | replay macro from `q` |
| `Y` / `P` | yank to / paste from the system clipboard |
| `<Esc>` | leave terminal mode |
| `<leader>yp` | yank absolute path of the current file |
| `<leader>ft` | format the selected markdown table |
| `<leader>?` | which-key: buffer-local keymaps |

| Key | Group |
| --- | --- |
| `<leader>ff/fg/fb/fh` | find files / live grep / buffers / help tags |
| `<leader>cf` | format buffer (conform, LSP fallback) |
| `<leader>xx/xX/xL/xQ` | diagnostics, buffer diagnostics, location list, quickfix |
| `<leader>cs/cl` | symbols, LSP definitions/references (Trouble) |
| `<leader>hs/hr/hS/hu/hR/hp` | git stage/reset hunk, buffer, undo, preview |
| `<leader>hb/tb/hd/hD/td` | git blame, line blame, diff this, diff vs HEAD, deleted lines |
| `gh/gd/gD` | LSP hover / definition / declaration |
| `<leader>ld/lD` | LSP diagnostics under cursor / toggle diagnostics |
| `<leader>th` | toggle inlay hints |

`lh` (in operator-pending and visual mode) selects the current git hunk.

### LaTeX (`tex` / `plaintex`)

| Key | Action |
| --- | --- |
| `<leader>ll` | compile (latexmk, continuous: rebuilds on save) |
| `<leader>lv` | open preview in zathura / jump to cursor (forward search) |
| `<leader>lt` | toggle table of contents |
| `<leader>le` / `<leader>lo` / `<leader>lg` | errors (quickfix) / compiler output / status |
| `<leader>lk` | stop the compiler |
| `<leader>lc` / `<leader>lC` | clean auxiliary files / clean everything incl. PDF |
| `<leader>lm` / `<leader>lr` | list TeX input maps / reload VimTeX state |

Ctrl + left click in zathura jumps back to the matching source line (inverse
search). Put `% !TEX program = xelatex` at the top of a file to pick the engine.

## Installation

### Manual

```bash
git clone git@github.com:mistgc/config.nvim ~/.config/nvim
nvim --headless -c 'quit'   # install plugins
nvim --headless -c 'lua require("nvim-treesitter").install({ "cpp", "rust", "python", "toml", "json", "yaml" }):wait()' -c 'quit'
```

`nvim-pack-lock.json` (written by `vim.pack` next to the config) is intentionally
**not** versioned in this repository; run `:lua vim.pack.update()` to refresh it.

### Self-extracting installer

Download `packed-nvim.run` from [Releases](https://github.com/mistgc/config.nvim/releases):

```bash
sudo ./packed-nvim.run              # install
sudo ./packed-nvim.run --uninstall  # remove (config and data are kept)
```

It installs the Neovim binary to `/opt/nvim`, this config to `~/.config/nvim`
and pre-compiled plugins/parsers to `~/.local/share/nvim`.

## Development

```bash
stylua .                    # format Lua (config in stylua.toml)
pre-commit run --all-files  # whitespace, YAML, StyLua
```

Building the installer locally:

```bash
OUTPUT_FILE_PATH=./packed-nvim.run ./scripts/pack-nvim.sh
```

The release workflow (`.github/workflows/release.yml`) runs on `v*` tags: it
installs the plugins, compiles the treesitter parsers and blink.cmp's Rust
matcher, then packages everything into `packed-nvim.run`.

## License

MIT
