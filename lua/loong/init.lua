-- loong.nvim 入口
local M = {}

M.palette = require("loong.palette")
local config = require("loong.config")

-- 当前正在显示的变体（含 `:colorscheme loong-paper` 这种临时变体）。
-- `:Loong` 的运行时开关靠它保持变体，不会一按开关就弹回默认。
local active_variant = nil

--- 保存配置，并自动把配色应用成 loong（含变体）。
--- 这样用户不用自己写 `vim.cmd.colorscheme("loong")`；`require("loong").setup({})`
--- 一调用，loong 就是当前配色。可在 `:colorscheme loong` 之前调用。
---@param opts? table
function M.setup(opts)
  local result = config.setup(opts)
  local variant = config.get().variant or "default"
  local name = variant == "default" and "loong" or ("loong-" .. variant)
  vim.cmd.colorscheme(name)
  return result
end

--- 当前显示的变体名（`load` 之后才有值）。
---@return string?
function M.active()
  return active_variant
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
  local opts = resolve(active_variant)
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

  local effective, palette = resolve(transient_variant)
  local variant = effective.variant
  active_variant = variant

  -- 改 'background' 会让 Neovim 重新 source 当前 g:colors_name（可能递归回上一个
  -- 变体，浅色/深色来回弹）。临时清空 colors_name 再改，改完复原，由本函数自己 set。
  local saved_colors = vim.g.colors_name
  vim.g.colors_name = nil
  vim.o.background = effective.background or "dark"
  vim.g.colors_name = saved_colors

  vim.cmd("hi clear")
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end

  if variant == nil or variant == "default" then
    vim.g.colors_name = "loong"
  else
    vim.g.colors_name = "loong-" .. variant
  end

  if type(effective.on_colors) == "function" then
    local ok, err = pcall(effective.on_colors, palette)
    if not ok then
      vim.notify("loong: on_colors 出错: " .. tostring(err), vim.log.levels.ERROR)
    end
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

  -- 默认开启：盘龙 logo（snacks dashboard）与印章（lualine mode 段）。
  -- 都只在「用户没显式配」时生效，不覆盖用户自己的设置。
  pcall(require("loong.logo").apply_default)
  pcall(require("loong.lualine").apply_default)

  return config.get()
end

return M
