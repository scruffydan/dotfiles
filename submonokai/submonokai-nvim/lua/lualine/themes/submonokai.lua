-- Lualine theme for SubMonokai
local colors = require("submonokai.palette")

-- Build fresh tables per mode: users customize Lualine themes in place.
local function mode(a_bg, a_fg, b_fg)
  return {
    a = { bg = a_bg, fg = a_fg, gui = "bold" },
    b = { bg = colors.lualine_bg_mid, fg = b_fg },
    c = { bg = colors.lualine_bg_dark, fg = colors.lualine_fg_muted },
  }
end

local function accented(accent)
  return mode(accent, colors.lualine_bg_mid, accent)
end

local function muted(b_fg)
  return mode(colors.lualine_bg_muted, colors.lualine_fg_dim, b_fg)
end

return {
  normal = muted(colors.white),
  insert = accented(colors.lualine_yellow),
  visual = accented(colors.red),
  replace = accented(colors.lualine_blue),
  command = accented(colors.white),
  terminal = accented(colors.white),
  inactive = muted(colors.lualine_fg_muted),
}
