-- loong.nvim 的 lualine 浅色主题：宣纸
local palette = require("loong.variants").resolve("paper")
return require("loong.lualine").build(palette)
