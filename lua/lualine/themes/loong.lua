-- loong.nvim 的 lualine 主题：跟随当前变体
local config = require("loong.config")
local palette = require("loong.variants").resolve(config.get().variant)
return require("loong.lualine").build(palette)
