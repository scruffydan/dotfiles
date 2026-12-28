-- SubMonokai color palette
-- Based on Sublime Text's Monokai theme

local c = {
  -- Base colors
  bg = "#272822",
  fg = "#F8F8F2",
  cursorline = "#383830",
  selection = "#49483E",
  comment = "#75715E",
  sidebar = "#171714",

  -- Accent colors
  red = "#ED3A2C",
  orange = "#FF9800",
  yellow = "#E6DC6D",
  magenta = "#FB2B71",
  green = "#B3E435",
  cyan = "#00DFF3",
  blue = "#0097F3",
  grey = "#808080",
  black = "#1D1E19",

  -- Lualine colors
  lualine_bg_dark = "#191916",     -- section c background
  lualine_bg_mid = "#2a2c25",      -- section b background
  lualine_bg_muted = "#504f44",    -- normal/inactive section a background
  lualine_fg_muted = "#7d7c71",    -- normal/inactive section b foreground
  lualine_fg_dim = "#9d9f98",      -- normal/inactive section a foreground
  lualine_yellow = "#fdf277",      -- insert mode accent
  lualine_blue = "#00a6ff",        -- replace mode accent
}

c.white = c.fg

-- Extended palette for UI
c.nontext = c.selection
c.linenr = c.comment
c.statusline = c.sidebar
c.menu_sel = c.selection
c.fold = c.cursorline

-- Diagnostics
c.diag_error = c.red
c.diag_warn = c.orange
c.diag_info = c.cyan
c.diag_hint = c.blue

-- Terminal colors in ANSI order (0-15). Green is yellow and yellow is orange
-- to match the theme's accents.
local term_white = "#F6EDEE"
c.terminal = {
  c.black, c.red, c.yellow, c.orange, c.blue, c.magenta, c.cyan, term_white,
  "#E0D75A", c.red, c.yellow, c.orange, c.blue, c.magenta, c.cyan, term_white,
}

-- Named terminal keys (term_red, term_bright_red, ...) for existing users.
for i, name in ipairs({ "black", "red", "green", "yellow", "blue", "magenta", "cyan", "white" }) do
  c["term_" .. name] = c.terminal[i]
  c["term_bright_" .. name] = c.terminal[i + 8]
end

return c
