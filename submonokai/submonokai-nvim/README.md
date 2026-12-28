# SubMonokai

A Monokai color scheme for Neovim, inspired by Sublime Text's default Monokai theme.

![SubMonokai in Neovim: Lua code with diagnostics, a dimmed Markdown split, and the Lualine theme](assets/screenshot.png)

## Requirements

- Neovim >= 0.13
- `termguicolors` enabled
- Treesitter (recommended for best syntax highlighting)

## Installation

### lazy.nvim

```lua
{
  "scruffydan/submonokai-nvim",
  priority = 1000,
  config = function()
    vim.cmd.colorscheme("submonokai")
  end,
}
```

### packer.nvim

```lua
use {
  "scruffydan/submonokai-nvim",
  config = function()
    vim.cmd.colorscheme("submonokai")
  end
}
```

## Configuration

```lua
require("submonokai").setup({
  italic_comments = true,  -- default: true
  transparent = false,     -- default: false
})
vim.cmd.colorscheme("submonokai")
```

`italic_comments` applies to syntax, Tree-sitter, and LSP comments. Matching highlights inherit customizations to standard groups such as `Comment` and `Function`.

## Features

- **Yank highlighting** - Visual feedback when yanking text
- **Focus dimming** - The background dims when a tmux pane loses focus (requires `set -g focus-events on` in tmux.conf). With `transparent = true`, the active window stays transparent through focus changes.
- **Insert mode cursor line** - With `cursorline` enabled, the line dims in Insert and Replace modes and returns to its previous color on exit, including Ctrl-C.
- **Inactive window dimming** - Non-focused windows have a slightly dimmed background
- **Terminal colors** - Full ANSI 16-color palette for terminal buffers

Focus and cursor line dimming preserve custom highlight attributes and leave linked groups alone.

## Lualine

A matching Lualine theme is included:

```lua
require("lualine").setup({
  options = {
    theme = "submonokai",
  },
})
```

## Color Palette

| Color      | Hex       | Usage                              |
|------------|-----------|-------------------------------------|
| Background | `#272822` | Editor background                   |
| Foreground | `#F8F8F2` | Default text                        |
| Red        | `#ED3A2C` | Control flow (if/for/return), errors |
| Magenta    | `#FB2B71` | Operators, tags, exceptions         |
| Green      | `#B3E435` | Neogit graph, Rainbow Delimiters    |
| Yellow     | `#E6DC6D` | Strings, functions, attributes      |
| Cyan       | `#00DFF3` | Keywords, imports, constants, builtins |
| Orange     | `#FF9800` | Types, parameters, string escapes, warnings |
| Blue       | `#0097F3` | Numbers, labels                     |
| Grey       | `#75715E` | Comments                            |
| Black      | `#1D1E19` | Gutter, inactive windows            |

## Plugin Support

- Treesitter (with language-specific highlights)
- LSP semantic tokens
- nvim-cmp
- Telescope
- NvimTree
- GitSigns
- Indent Blankline
- Which-key
- Lazy.nvim
- Mason
- Neogit
- Lualine
- Rainbow Delimiters

## Testing

Run the tests from the repository root with Neovim 0.13 or later:

```sh
nvim --headless -u NONE -i NONE -n -l tests/focus.lua
nvim --headless -u NONE -i NONE -n -l tests/syntax.lua
```

Each test prints nothing and exits with status 0 when it passes.

---

*Theme based on ErichDonGubler's [vim-sublime-monokai](https://github.com/ErichDonGubler/vim-sublime-monokai)*
