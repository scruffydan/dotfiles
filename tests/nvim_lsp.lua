-- Run from the repository root with nvim --clean --headless -l tests/nvim_lsp.lua
vim.g.mapleader = " "
dofile("nvim/lua/lsp.lua")

-- Use real configs without launching servers or requiring Mason.
for _, name in ipairs({ "harper_ls", "other", "disabled" }) do
  vim.lsp.config(name, { cmd = { "unused" }, filetypes = { "test_lsp" } })
end
vim.lsp.enable({ "harper_ls", "other" })

local function toggle(key)
  vim.fn.maparg(" t" .. key, "n", false, true).callback()
end

for _, expected in ipairs({ false, true }) do
  toggle("l")
  toggle("h")
  assert(#vim.lsp.get_configs({ enabled = true }) == 0)
  toggle("l")
  assert(vim.lsp.is_enabled("harper_ls") == expected)
  assert(vim.lsp.is_enabled("other"))
  assert(not vim.lsp.is_enabled("disabled"))
end
