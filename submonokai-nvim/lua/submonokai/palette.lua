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

  -- Diff backgrounds: green, orange, and red mixed into bg, so code keeps its own colors
  diff_add = "#353b24",
  diff_change = "#38311f",
  diff_text = "#523e1b",
  diff_delete = "#3f2a23",

  -- Lualine colors
  lualine_bg_dark = "#191916",     -- section c background
  lualine_bg_mid = "#2a2c25",      -- section b background
  lualine_bg_muted = "#504f44",    -- normal/inactive section a background
  lualine_fg_muted = "#7d7c71",    -- section c and inactive section b foreground
  lualine_fg_dim = "#9d9f98",      -- normal/inactive section a foreground
  lualine_yellow = "#fdf277",      -- insert mode accent
  lualine_blue = "#00a6ff",        -- replace mode accent
}

-- Terminal colors. Green is yellow and yellow is orange to match the theme's accents.
-- Users can change these keys (term_red, term_bright_red, ...) before loading the theme.
for name, color in pairs({
  black = c.black, red = c.red, green = c.yellow, yellow = c.orange,
  blue = c.blue, magenta = c.magenta, cyan = c.cyan, white = "#F6EDEE",
}) do
  c["term_" .. name] = color
  c["term_bright_" .. name] = color
end
c.term_bright_black = "#E0D75A"

return c
