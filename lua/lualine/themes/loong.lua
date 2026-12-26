-- loong.nvim 的 lualine 主题：跟随当前显示的变体与 on_colors 改动
local palette = require("loong.colorscheme").palette_for()
return require("loong.lualine").build(palette)
