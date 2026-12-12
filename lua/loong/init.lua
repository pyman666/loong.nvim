-- loong.nvim 入口
local M = {}

M.palette = require("loong.palette")
local config = require("loong.config")

--- 保存配置。可在 `:colorscheme loong` 之前调用。
---@param opts? table
function M.setup(opts)
  return config.setup(opts)
end

--- 计算生效配置：用户显式值 > 变体默认值 > 全局默认值。
---@param variant? string 本次渲染使用的变体（nil = 用 config.variant）
---@return table opts
---@return table palette
local function resolve(variant)
  local current = config.get()
  local use_variant = variant or current.variant
  local variants = require("loong.variants")
  local palette, override = variants.resolve(use_variant)

  local opts = vim.deepcopy(current)
  opts.variant = use_variant
  for key, value in pairs(override) do
    if not config.is_explicit(key) then
      opts[key] = value
    end
  end
  return opts, palette
end

--- 取当前生效配置（已叠加变体默认值），供 `:Loong info` 使用。
---@return table
function M.opts()
  local opts = resolve()
  return opts
end

--- 应用主题。`colors/loong.lua` 会调用它；也可以手动 `require("loong").load()`。
--- opts.variant 若提供，仅本次渲染生效，不写入持久 config（供
--- `colors/loong-blade.lua` 预览 blade，避免「看过 blade 后被粘住」）。
---@param opts? table
function M.load(opts)
  local transient_variant = nil
  if opts then
    transient_variant = opts.variant
    local persist = vim.deepcopy(opts)
    persist.variant = nil
    if next(persist) ~= nil then
      config.setup(persist)
    end
  end

  vim.o.termguicolors = true
  vim.o.background = "dark"

  vim.cmd("hi clear")
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end

  local effective, palette = resolve(transient_variant)
  local variant = effective.variant
  if variant == nil or variant == "default" then
    vim.g.colors_name = "loong"
  else
    vim.g.colors_name = "loong-" .. variant
  end

  require("loong.highlights").apply(effective, palette)
  require("loong.borders").apply(effective, palette)
  require("loong.winsep").setup(effective, palette)

  if effective.terminal_colors then
    for i = 0, 15 do
      vim.g["terminal_color_" .. i] = palette.terminal[i + 1]
    end
  else
    -- 关掉时清掉全局变量，否则新建 terminal 仍沿用旧主题色
    for i = 0, 15 do
      vim.g["terminal_color_" .. i] = nil
    end
  end

  require("loong.command").setup()

  return config.get()
end

return M
