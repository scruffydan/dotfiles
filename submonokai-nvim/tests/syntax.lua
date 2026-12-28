-- From the plugin root: nvim --headless -u NONE -i NONE -n -l tests/syntax.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())

local function highlight(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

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
