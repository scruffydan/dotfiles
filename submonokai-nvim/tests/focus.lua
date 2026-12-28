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
  vim.cmd.doautocmd("FocusLost")
  local dimmed = vim.deepcopy(normal)
  dimmed.bg = unfocused
  assert(vim.deep_equal(highlight("Normal"), dimmed), "FocusLost should only change the background")
  vim.cmd.doautocmd("FocusGained")
  assert(vim.deep_equal(highlight("Normal"), normal), "FocusGained failed to restore Normal")
end

local function check_insert(keys, dim)
  local original = highlight("CursorLine")
  local during
  vim.api.nvim_create_autocmd("ModeChanged", {
    pattern = "n:[iR]*",
    once = true,
    callback = function()
      during = highlight("CursorLine")
    end,
  })
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "nx", false)
  local expected = vim.deepcopy(original)
  if dim then
    expected.bg = black
  end
  assert(vim.deep_equal(during, expected), keys .. " unexpected highlight during insert")
  assert(vim.deep_equal(highlight("CursorLine"), original), keys .. " failed to restore CursorLine")
end

local function check_default()
  local normal, cursorline = highlight("Normal"), highlight("CursorLine")
  for _, event in ipairs({ "FocusLost", "FocusGained" }) do
    vim.cmd.doautocmd(event)
    assert(vim.deep_equal(highlight("Normal"), normal), event .. " changed default Normal")
    assert(vim.deep_equal(highlight("CursorLine"), cursorline), event .. " changed default CursorLine")
  end
  check_insert("i<C-c>", false)
  assert(callback_count() == 0, "callbacks survived switch")
end

vim.cmd.colorscheme("submonokai")
check_focus(bg, black) -- Default configuration before setup.
check_insert("i<C-c>", true)
vim.api.nvim_set_hl(0, "Normal", { fg = "#abcdef", bg = "#222222", bold = true })
check_focus(0x222222, black)
vim.cmd.doautocmd("FocusLost")
vim.api.nvim_set_hl(0, "Normal", { fg = "#abcdef", bg = "#333333" })
vim.cmd.doautocmd("FocusGained")
assert(highlight("Normal").bg == 0x333333, "FocusGained overwrote a newer background")
vim.api.nvim_set_hl(0, "CursorLine", { link = "Visual" })
check_insert("i<Esc>", false)
assert(vim.api.nvim_get_hl(0, { name = "CursorLine" }).link == "Visual", "lost CursorLine link")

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

  vim.api.nvim_set_hl(0, "CursorLine", { underline = true, sp = "#abcdef" })
  check_insert("i<Esc>", true)
  check_insert("R<C-c>", true)

  vim.cmd.colorscheme("default")
  assert(callback_count() == 0, "ColorScheme did not clear callbacks")
  check_default()
end

vim.cmd.colorscheme("submonokai")
vim.cmd("noautocmd colorscheme default")
check_default()
