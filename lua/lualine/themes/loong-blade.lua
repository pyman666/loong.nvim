-- loong.nvim 高对比变体的 lualine 主题（含 on_colors 改动）
local palette = require("loong.colorscheme").palette_for("blade")
return require("loong.lualine").build(palette)
