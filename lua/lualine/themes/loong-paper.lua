-- loong.nvim 的 lualine 浅色主题：宣纸（含 on_colors 改动）
local palette = require("loong.colorscheme").palette_for("paper")
return require("loong.lualine").build(palette)
