-- From the plugin root: nvim --headless -u NONE -i NONE -n -l tests/syntax.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())

local function highlight(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

-- Palette changes made before loading should reach the terminal colors.
local palette = require("submonokai.palette")
local term_red, term_bright_white = palette.term_red, palette.term_bright_white
palette.term_red, palette.term_bright_white = "#123456", "#654321"
vim.cmd.colorscheme("submonokai")
assert(vim.g.terminal_color_1 == "#123456" and vim.g.terminal_color_15 == "#654321", "ignored term_* changes")
palette.term_red, palette.term_bright_white = term_red, term_bright_white

for _, italic in ipairs({ false, true }) do
  require("submonokai").setup({ italic_comments = italic })
  vim.cmd.colorscheme("submonokai")
  for _, name in ipairs({ "Comment", "SpecialComment", "@comment", "@lsp.type.comment" }) do
    assert((highlight(name).italic or false) == italic, name .. " ignored italic_comments")
  end
end

-- Overrides applied after the colorscheme should reach both syntax engines.
vim.api.nvim_set_hl(0, "Function", { fg = "#123456", bold = true })
for _, name in ipairs({ "@function.call", "@lsp.type.function", "@lsp.type.method" }) do
  assert(vim.deep_equal(highlight(name), highlight("Function")), name .. " ignored Function override")
end
