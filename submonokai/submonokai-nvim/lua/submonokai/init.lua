local M = {}

-- Update just the background. Leave user links and intervening changes intact.
local function background_dimmer(group, color)
  local dimmed = vim.api.nvim_get_color_by_name(color)
  local original
  return function(dim)
    local current = vim.api.nvim_get_hl(0, { name = group })
    local function set_bg(bg)
      -- Without cterm, Neovim would copy the GUI styles over it.
      vim.api.nvim_set_hl(0, group, { bg = bg, cterm = current.cterm or {}, update = true })
    end
    if current.link then
      original = nil
    elseif dim and current.bg ~= dimmed then
      original = current.bg or "NONE"
      set_bg(dimmed)
    elseif not dim and original then
      if current.bg == dimmed then
        set_bg(original)
      end
      original = nil
    end
  end
end

local function setup_autocmds(opts, colors)
  local augroup = vim.api.nvim_create_augroup("Submonokai", { clear = true })

  -- Run only while this theme is active, and otherwise remove these autocommands.
  -- Checking every time also covers switches that don't fire ColorScheme.
  local function on(events, desc, callback)
    vim.api.nvim_create_autocmd(events, {
      group = augroup,
      desc = desc,
      callback = function(event)
        if vim.g.colors_name == "submonokai" then
          callback(event)
        else
          vim.api.nvim_clear_autocmds({ group = augroup })
        end
      end,
    })
  end

  local dim_cursorline = background_dimmer("CursorLine", colors.black)
  -- Ctrl-C skips InsertLeave, but still triggers ModeChanged.
  -- ColorScheme covers reloads in insert mode, after the user's own changes.
  on({ "ModeChanged", "ColorScheme" }, "Dim the cursor line in insert mode", function()
    dim_cursorline(vim.api.nvim_get_mode().mode:find("^[iR]") ~= nil)
  end)

  -- Dim opaque backgrounds. tmux needs `set -g focus-events on` for this.
  if not opts.transparent then
    local dim_normal = background_dimmer("Normal", colors.black)
    on({ "FocusLost", "FocusGained" }, "Dim the background while unfocused", function(event)
      dim_normal(event.event == "FocusLost")
    end)
  end

  on("TextYankPost", "Highlight yanked text", function()
    vim.hl.hl_op({ higroup = "YankHighlight", timeout = 200 })
  end)
end

local defaults = {
  italic_comments = true,
  transparent = false,
}

M.setup = function(opts)
  M.opts = vim.tbl_extend("force", defaults, opts or {})
end
M.setup()

M.load = function()
  if vim.fn.has("nvim-0.13") ~= 1 then
    vim.notify("submonokai: requires Neovim 0.13 or higher", vim.log.levels.ERROR)
    return
  end

  vim.o.background = "dark"
  vim.cmd.highlight("clear")
  vim.o.termguicolors = true
  vim.g.colors_name = "submonokai"

  local colors = require("submonokai.palette")
  for i, name in ipairs({ "black", "red", "green", "yellow", "blue", "magenta", "cyan", "white" }) do
    vim.g["terminal_color_" .. (i - 1)] = colors["term_" .. name]
    vim.g["terminal_color_" .. (i + 7)] = colors["term_bright_" .. name]
  end
  for group, setting in pairs(require("submonokai.groups").setup(M.opts)) do
    vim.api.nvim_set_hl(0, group, setting)
  end
  setup_autocmds(M.opts, colors)
end

return M
