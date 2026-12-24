# Neovim config (felix)

Personal config built on Neovim's native `vim.pack`, with Colemak layout support. Currently used on Neovim 0.14 (development build).

## Requirements

- Neovim 0.13 or newer
- `git`, a C compiler, `tree-sitter-cli`
- Node.js and `npm` (some LSP servers, `prettier`)
- `deno` (to build `peek.nvim`)
- `wl-clipboard` (Wayland), a Nerd Font
- `stylua`, `prettier`, `php-cs-fixer` (formatting)

On CachyOS/Arch:

```bash
sudo pacman -S git gcc tree-sitter-cli nodejs npm deno wl-clipboard stylua prettier
```

Install `php-cs-fixer` from inside Neovim with `:MasonInstall php-cs-fixer`.

## Installation

```bash
git clone <repo> ~/.config/nvim
nvim
```

The first launch downloads plugins and parsers. Wait for it to finish, then restart.

## Structure

```text
init.lua              entry point, leader = Space
lua/felix/            options, keymaps, autocmds, utils, haunts
plugin/               loaded automatically, in filename order
  00-pack.lua         build hooks, plugin update/clean
  10-ui.lua           theme, mini.nvim, cmdline, incline
  20-treesitter.lua   parsers, highlighting, folds, autotag
  25-rainbow.lua      rainbow brackets (blink.pairs)
  30-completion.lua   blink.cmp, snippets
  40-lsp.lua          Mason, LSP, diagnostics, Trouble
  50-format.lua       conform (format on save)
  60-tools.lua        Harpoon, terminal, Zen, Undotree, Peek
after/lsp/            per-server LSP overrides
after/ftplugin/       per-filetype settings
```

## Keymaps

`<leader>` is `Space`. Press `<leader>` and wait to see hints.

### Colemak (on by default, toggle with `<leader>lc`)

| Key | Action |
|---|---|
| `n` `e` `i` | down, up, right (`h` is still left) |
| `u` / `U` | enter Insert mode |
| `l` | undo |
| `m` / `M` | next / previous search match |

### General

| Key | Action |
|---|---|
| `<leader>w` / `<leader>q` | save / quit |
| `ss` / `sv` | horizontal / vertical split |
| `<C-arrows>` | move between windows (tmux aware) |
| `<Tab>` / `<S-Tab>` | next / previous buffer |
| `<leader>c` / `<leader>bd` | close buffer / delete hidden buffers |
| `<leader>R` | replace word under cursor |
| `+` / `-` | increment / decrement number |
| `<leader>yf` / `<leader>yp` | copy relative / absolute path with line number |
| `<leader>yc` (Visual) | copy selection as a Markdown code block |
| `<leader>j` | open `package.json` |
| `<C-x>` (Terminal) | back to Normal mode |

### Files and navigation

| Key | Action |
|---|---|
| `<leader><leader>` | find files |
| `<leader>pg` / `pb` / `ph` | grep / buffers / help |
| `<leader>po` / `pO` | recent files / recent in current directory |
| `<leader>e` | file explorer |
| `<leader>ha` / `hh` / `hn` / `hp` | Harpoon: add / menu / next / previous |
| `<leader>m` / `M` | minimap / focus minimap |

### LSP, diagnostics, formatting

| Key | Action |
|---|---|
| `gd` | go to definition |
| `<leader>ta` | code action |
| `<leader>td` / `tr` / `ti` / `tt` | definitions / references / implementations / types |
| `<leader>ts` | symbols |
| `<leader>xx` / `xX` | workspace / buffer diagnostics |
| `[q` / `]q` | previous / next Trouble or quickfix item |
| `<leader>f` | format |
| `:FormatToggle` | toggle format on save (`!` for current buffer only) |

### Completion

| Key | Action |
|---|---|
| `<C-Space>` | show completion / documentation |
| `<CR>` | accept |
| `<Tab>` / `<S-Tab>` | next / previous item, jump in snippet |
| `<C-e>` | close |

### Tools

| Key | Action |
|---|---|
| `<leader>T` | terminal |
| `<leader>z` | Zen mode |
| `<leader>u` | Undotree |
| `<leader>gd` | diff overlay |
| `<leader>ll` | trim trailing whitespace |
| `<leader>pm` | Markdown preview (Peek) |
| `<leader>na` / `nn` | Haunts: add note / open panel |
| `<leader>nd` / `nD` / `nP` | delete notes on line / buffer / project |

## Languages

LSP: Lua, TypeScript/JavaScript, HTML, CSS, JSON, Docker, PHP (Intelephense), Python (Pyright + Ruff).

## Plugin management

| Key / command | Action |
|---|---|
| `<leader>U` | update (`:write` to confirm, `:q` to cancel) |
| `<leader>pc` | remove plugins no longer declared |
| `:checkhealth vim.pack` | check plugins |

Add a plugin with `vim.pack.add` in the matching file under `plugin/`. Commit `nvim-pack-lock.json` to keep versions reproducible.

## Troubleshooting

- Treesitter query errors: run `:TSUpdate`, then restart.
- Deprecated API warnings: run `:checkhealth vim.deprecated`.
- Peek does not open: run `deno task --quiet build:fast` in `~/.local/share/nvim/site/pack/core/opt/peek.nvim`.
