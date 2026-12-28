local M = {}

local TRANSPARENTS = {
  "Normal",
  "SignColumn",
  "NvimTreeNormal",
  "NvimTreeVertSplit",
}

local function apply_term_colors(colors)
  for i, color in ipairs(colors.terminal) do
    vim.g["terminal_color_" .. (i - 1)] = color
  end
  vim.g.terminal_color_background = colors.bg
  vim.g.terminal_color_foreground = colors.fg
end

local function apply(opts, colors)
  apply_term_colors(colors)
  local groups = require("submonokai.groups").setup(opts)

  if opts.transparent then
    for _, group in ipairs(TRANSPARENTS) do
      groups[group].bg = nil
    end
  end

  for group, setting in pairs(groups) do
    vim.api.nvim_set_hl(0, group, setting)
  end
end

-- Update just the background. Leave user links and intervening changes intact.
local function background_dimmer(group, color)
  local dimmed = vim.api.nvim_get_color_by_name(color)
  local original
  return function(dim)
    local current = vim.api.nvim_get_hl(0, { name = group })
    if current.link then
      original = nil
    elseif dim and not original then
      original = current.bg or "NONE"
      vim.api.nvim_set_hl(0, group, { bg = color, update = true })
    elseif not dim and original then
      if current.bg == dimmed then
        vim.api.nvim_set_hl(0, group, { bg = original, update = true })
      end
      original = nil
    end
  end
end

local function setup_autocmds(opts, colors)
  local augroup = vim.api.nvim_create_augroup("Submonokai", { clear = true })

  -- ColorScheme can be replayed or suppressed, so check the active theme
  -- before applying any highlights as well as when a switch is announced.
  local function on(events, options)
    local callback = options.callback
    options.group = augroup
    options.callback = function(event)
      if vim.g.colors_name ~= "submonokai" then
        vim.api.nvim_clear_autocmds({ group = augroup })
      elseif callback then
        callback(event)
      end
    end
    vim.api.nvim_create_autocmd(events, options)
  end

  on("ColorScheme", { desc = "Clear Submonokai callbacks when switching themes" })

  on("TextYankPost", {
    desc = "Highlight yanked text",
    callback = function()
      vim.hl.hl_op({
        higroup = 'YankHighlight',
        timeout = 200,
      })
    end,
  })

  -- Dim opaque backgrounds with `set -g focus-events on` in tmux.conf.
  if not opts.transparent then
    local dim_normal = background_dimmer("Normal", colors.black)
    on({ "FocusLost", "FocusGained" }, {
      desc = "Dim the background while unfocused",
      callback = function(event)
        dim_normal(event.event == "FocusLost")
      end,
    })
  end

  -- Ctrl-C skips InsertLeave, but still triggers ModeChanged.
  local dim_cursorline = background_dimmer("CursorLine", colors.black)
  on("ModeChanged", {
    pattern = { "*:[iR]*", "[iR]*:*" },
    desc = "Dim the cursor line in insert mode",
    callback = function()
      dim_cursorline(vim.v.event.new_mode:match("^[iR]") ~= nil)
    end,
  })
end

M.opts = {
  italic_comments = true,
  transparent = false,
}

M.setup = function(opts)
  M.opts = vim.tbl_deep_extend("force", M.opts, opts or {})
end

M.load = function()
  if vim.fn.has("nvim-0.13") ~= 1 then
    vim.notify("submonokai: requires Neovim 0.13 or higher", vim.log.levels.ERROR)
    return
  end

  if vim.g.colors_name then
    vim.cmd("hi clear")
  end

  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end

  vim.o.background = "dark"
  vim.o.termguicolors = true
  vim.g.colors_name = "submonokai"

  local colors = require("submonokai.palette")
  apply(M.opts, colors)
  setup_autocmds(M.opts, colors)
end

return M
