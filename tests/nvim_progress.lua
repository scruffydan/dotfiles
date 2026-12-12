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

local function expect(text, absent)
  local ok = vim.wait(500, function()
    local line = rendered()
    return line:find(text, 1, true) ~= nil and not (absent and line:find(absent, 1, true))
  end)
  assert(ok, "Unexpected statusline: " .. rendered())
end

-- In-process servers exercise Neovim's real $/progress handling without Mason.
local function server(name)
  local dispatch
  local id = assert(vim.lsp.start({
    name = name,
    cmd = function(handlers)
      dispatch = handlers
      return {
        request = function(_, _, reply)
          reply(nil, { capabilities = {} })
          return true, 1
        end,
        notify = function() return true end,
        is_closing = function() return false end,
        terminate = function() handlers.on_exit(0, 0) end,
      }
    end,
  }))
  return function(token, value)
    dispatch.notification("$/progress", { token = token, value = value })
  end, vim.lsp.get_client_by_id(id)
end

local first, client = server("alpha")
local second, other = server("beta")
local function native(status)
  vim.api.nvim_echo({ { "Test" } }, false, {
    kind = "progress", source = "test", title = "Build", id = "build", status = status, percent = 45,
  })
end

require("lualine").refresh({ place = { "statusline" }, force = true })
local idle = rendered()
native("running")
expect("45%(1)")
first(1, { kind = "begin", title = "Indexing %{1+1}", percentage = 0 })
expect("alpha Indexing %{1+1} 0%")
first(1, { kind = "report", percentage = 60 })
first(1, { kind = "report", message = "Reading files" })
first("1", { kind = "begin", title = "Scanning" })
second(1, { kind = "begin", title = "Loading" })
expect("beta Loading")
expect("alpha Indexing %{1+1} 60%")
expect("45%(1)")
first(1, { kind = "end" })
expect("alpha Scanning", "Indexing")
native("success")
expect("beta Loading", "45%(1)")
client:stop(true)
expect("beta Loading", "alpha Scanning")
second(1, { kind = "end" })
expect(idle)
other:stop(true)
