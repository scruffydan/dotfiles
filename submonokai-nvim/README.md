# SubMonokai

A Monokai color scheme for Neovim, inspired by Sublime Text's default Monokai theme.

![SubMonokai in Neovim: Lua code with diagnostics, a dimmed Markdown split, and the Lualine theme](assets/screenshot.png)

## Requirements

- Neovim >= 0.13
- A terminal with true color support
- Tree-sitter (recommended for best syntax highlighting)

## Installation

### lazy.nvim

```lua
{
  "scruffydan/submonokai-nvim",
  lazy = false,
  priority = 1000,
  config = function()
    vim.cmd.colorscheme("submonokai")
  end,
}
```

### vim.pack (built in)

```lua
vim.pack.add({ "https://github.com/scruffydan/submonokai-nvim" })
vim.cmd.colorscheme("submonokai")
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

To change highlights, use a `ColorScheme` autocommand so your changes survive a reload:

```lua
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "submonokai",
  callback = function()
    vim.api.nvim_set_hl(0, "Function", { fg = "#B3E435" })
  end,
})
```

Create it before loading the theme. Dimming and yank highlighting turn off if another colorscheme loads this one and changes `g:colors_name`.

## Features

- **Yank highlighting** - Visual feedback when yanking text
- **Focus dimming** - The background dims when Neovim loses focus, in terminals that report it. In tmux, this requires `set -g focus-events on` in tmux.conf. With `transparent = true`, the active window stays transparent through focus changes.
- **Insert mode cursor line** - With `cursorline` enabled, the line dims in Insert and Replace modes and returns to its previous color on exit, including Ctrl-C.
- **Inactive window dimming** - Non-focused windows have a slightly dimmed background
- **Diff tints** - Added, changed, and removed lines get a green, orange, or red background tint, and the code keeps its own colors
- **Terminal colors** - Full ANSI 16-color palette for terminal buffers. To change one, set its key before loading the theme, such as `require("submonokai.palette").term_red = "#FF0000"`. Bright colors use `term_bright_red` and so on. Terminals that are already open keep their colors, and new ones keep this palette if you switch to a theme that doesn't set one.

Focus and cursor line dimming restore custom colors and styles, and leave linked groups alone. A `CursorLine` background set to `bg` comes back as a fixed color, so use `NONE` if it should follow `Normal`.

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
| Comment    | `#75715E` | Comments                            |
| Black      | `#1D1E19` | Gutter, inactive windows            |

## Plugin Support

- Tree-sitter (with language-specific highlights)
- LSP semantic tokens
- blink.cmp
- nvim-cmp
- Telescope
- NvimTree
- GitSigns
- Indent Blankline
- Which-key
- Lazy.nvim
- Snacks (diffs)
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
