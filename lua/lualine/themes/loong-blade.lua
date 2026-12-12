-- loong.nvim 高对比变体的 lualine 主题
local palette = require("loong.variants").resolve("blade")
return require("loong.lualine").build(palette)
