-- Run from the repository root with nvim --clean --headless -l tests/nvim_lsp.lua
vim.g.mapleader = " "
dofile("nvim/lua/lsp.lua")

-- Use real configs without launching servers or requiring Mason.
for _, name in ipairs({ "harper_ls", "other", "disabled" }) do
  vim.lsp.config(name, { cmd = { "unused" }, filetypes = { "test_lsp" } })
end
vim.lsp.enable({ "harper_ls", "other" })

local toggle = vim.fn.maparg(" tl", "n", false, true).callback
toggle()
assert(#vim.lsp.get_configs({ enabled = true }) == 0)
toggle()
assert(vim.lsp.is_enabled("harper_ls"))
assert(vim.lsp.is_enabled("other"))
assert(not vim.lsp.is_enabled("disabled"))
