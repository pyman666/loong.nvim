-- loong.nvim 的 lualine 主题：跟随当前显示的变体（含 loong-paper 浅色）
local loong = require("loong")
local variant = loong.active() or require("loong.config").get().variant
local palette = require("loong.variants").resolve(variant)
return require("loong.lualine").build(palette)
