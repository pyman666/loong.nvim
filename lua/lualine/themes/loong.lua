-- loong.nvim 的 lualine 主题
local p = require("loong.palette")

local function bar(fg, bg, bold)
  return { fg = fg, bg = bg, gui = bold and "bold" or nil }
end

return {
  normal = {
    a = bar(p.bg, p.red_bright, true),
    b = bar(p.fg, p.surface),
    c = bar(p.muted, p.bg_alt),
  },
  insert = {
    a = bar(p.bg, p.green_bright, true),
    b = bar(p.fg, p.surface),
    c = bar(p.muted, p.bg_alt),
  },
  visual = {
    a = bar(p.bg, p.gold, true),
    b = bar(p.fg, p.surface),
    c = bar(p.muted, p.bg_alt),
  },
  replace = {
    a = bar(p.bg, p.red, true),
    b = bar(p.fg, p.surface),
    c = bar(p.muted, p.bg_alt),
  },
  command = {
    a = bar(p.bg, p.blue, true),
    b = bar(p.fg, p.surface),
    c = bar(p.muted, p.bg_alt),
  },
  terminal = {
    a = bar(p.bg, p.cyan, true),
    b = bar(p.fg, p.surface),
    c = bar(p.muted, p.bg_alt),
  },
  inactive = {
    a = bar(p.muted, p.bg_alt),
    b = bar(p.muted, p.bg_alt),
    c = bar(p.muted2, p.bg_alt),
  },
}
