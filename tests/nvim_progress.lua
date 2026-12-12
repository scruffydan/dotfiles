-- Run from the repository root after installing the configured plugins.
-- nvim --clean --headless -l tests/nvim_progress.lua
local lazy = vim.fn.stdpath("data") .. "/lazy/"
for _, plugin in ipairs({ "lualine.nvim", "submonokai-nvim", "nvim-web-devicons", "sidekick.nvim", "snacks.nvim" }) do
  vim.opt.rtp:prepend(lazy .. plugin)
end
vim.o.columns = 200
dofile("nvim/lua/plugins/lualine.lua").config()

-- Read the installed statusline after Lualine's queued refresh.
local function rendered()
  return vim.api.nvim_eval_statusline(vim.wo.statusline, { maxwidth = vim.o.columns }).str
end

local function progress(status)
  vim.api.nvim_echo({ { "Test" } }, false, {
    kind = "progress", source = "test", title = "Build", id = "build", status = status, percent = 45,
  })
end

require("lualine").refresh({ place = { "statusline" }, force = true })
local idle = rendered()
progress("running")
assert(vim.wait(500, function() return rendered():find("45%(1)", 1, true) ~= nil end), "Missing progress")
progress("success")
assert(vim.wait(500, function() return rendered() == idle end), "Progress did not clear")
