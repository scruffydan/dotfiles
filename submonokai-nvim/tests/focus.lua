-- Neovim 0.13, from the plugin root: nvim --headless -u NONE -i NONE -n -l tests/focus.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())

local colors = require("submonokai.palette")
local bg = vim.api.nvim_get_color_by_name(colors.bg)
local black = vim.api.nvim_get_color_by_name(colors.black)

local function highlight(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local function callback_count()
  return #vim.api.nvim_get_autocmds({ group = "Submonokai" })
end

local function check_focus(focused, unfocused)
  local normal = highlight("Normal")
  assert(normal.bg == focused, "unexpected initial background")
  vim.cmd.doautocmd("FocusLost")
  assert(highlight("Normal").bg == unfocused, "wrong background after FocusLost")
  vim.cmd.doautocmd("FocusGained")
  assert(vim.deep_equal(highlight("Normal"), normal), "FocusGained failed to restore Normal")
end

local function check_default()
  local normal, cursorline = highlight("Normal"), highlight("CursorLine")
  for _, event in ipairs({ "FocusLost", "FocusGained", "InsertEnter", "InsertLeave" }) do
    vim.cmd.doautocmd(event)
    assert(vim.deep_equal(highlight("Normal"), normal), event .. " changed default Normal")
    assert(vim.deep_equal(highlight("CursorLine"), cursorline), event .. " changed default CursorLine")
  end
  assert(callback_count() == 0, "callbacks survived switch")
end

vim.cmd.colorscheme("submonokai")
check_focus(bg, black) -- Default configuration before setup.

for _, transparent in ipairs({ true, false }) do
  require("submonokai").setup({ transparent = transparent })
  vim.cmd.colorscheme("submonokai")
  local count = callback_count()
  vim.cmd.colorscheme("submonokai")
  assert(not pcall(vim.cmd.colorscheme, "submonokai_missing"))
  vim.cmd.doautocmd("ColorScheme")
  assert(count > 0 and callback_count() == count, "reload or refresh changed callbacks")
  if transparent then
    check_focus(nil, nil)
  else
    check_focus(bg, black)
  end

  local cursorline = highlight("CursorLine")
  vim.cmd.doautocmd("InsertEnter")
  assert(highlight("CursorLine").bg == black, "InsertEnter failed to dim CursorLine")
  vim.cmd.doautocmd("InsertLeave")
  assert(vim.deep_equal(highlight("CursorLine"), cursorline), "InsertLeave failed to restore CursorLine")

  vim.cmd.colorscheme("default")
  assert(callback_count() == 0, "ColorScheme did not clear callbacks")
  check_default()
end

vim.cmd.colorscheme("submonokai")
vim.cmd("noautocmd colorscheme default")
check_default()
