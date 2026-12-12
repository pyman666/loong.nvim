-- loong.nvim 入口
local M = {}

M.palette = require("loong.palette")
local config = require("loong.config")

--- 保存配置。可在 `:colorscheme loong` 之前调用。
---@param opts? table
function M.setup(opts)
  return config.setup(opts)
end

--- 应用主题。`colors/loong.lua` 会调用它；也可以手动 `require("loong").load()`。
---@param opts? table
function M.load(opts)
  if opts then
    config.setup(opts)
  end

  vim.o.termguicolors = true
  vim.o.background = "dark"

  vim.cmd("hi clear")
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end
  local variants = require("loong.variants")
  local palette, override = variants.resolve(config.get().variant)
  local opts = vim.tbl_deep_extend("force", config.get(), override)

  local variant = config.get().variant
  if variant == nil or variant == "default" then
    vim.g.colors_name = "loong"
  else
    vim.g.colors_name = "loong-" .. variant
  end

  require("loong.highlights").apply(opts, palette)
  require("loong.borders").apply(opts, palette)
  require("loong.winsep").setup(opts)

  if opts.terminal_colors then
    for i = 0, 15 do
      vim.g["terminal_color_" .. i] = palette.terminal[i + 1]
    end
  end

  require("loong.command").setup()

  return config.get()
end

return M
