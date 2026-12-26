-- loong.nvim 配色层：变体解析、高亮组、terminal 16 色、时辰点缀与 background 同步。
-- 与 UI 组件（borders / winsep / lualine / logo）完全解耦，可独立运行于 colorscheme 模式。
local M = {}

local config = require("loong.config")

-- 当前正在显示的变体（含 `:colorscheme loong-paper` 这种临时变体）。
-- `:Loong` 的运行时开关靠它保持变体，不会一按开关就弹回默认。
local active_variant = nil
-- 最近一次 load 的 palette / 生效配置 / 时辰下标 / 变体原框色，供跨时辰局部刷新。
local active_palette, active_opts, accent_index, active_border_base
-- 上一次 load 后的 'background'，以及最近用过的深色变体。
-- 用户改 'background' 时 Neovim 会重入 colors/loong.lua：靠这两个值认出
-- 「这是背景切换」而不是普通重载，从而自动换到对应的深浅变体。
local last_background, last_dark_variant
-- 正在把变体的 'background' 同步给 Neovim（异步写，避免 sourcing 期间重入）。
local syncing_background = false

--- 当前 Neovim 激活的配色是否是 loong（含已注册变体）。
--- 查 variants.definitions 而不是泛前缀匹配，避免误认外部 `loong-*` 配色。
---@return boolean
function M.is_active()
  local name = tostring(vim.g.colors_name or "")
  if name == "loong" then
    return true
  end
  local suffix = name:match("^loong%-(.+)$")
  return suffix ~= nil and require("loong.variants").definitions[suffix] ~= nil
end

--- 当前显示的变体名（`load` 之后才有值）。
---@return string?
function M.active()
  return active_variant
end

--- 当前正在显示的色板（`load` 之后且 loong 配色激活时才有值）。
--- 切到别的配色或进入纯组件模式后返回 nil，避免返回上一个主题的残留色板。
---@return table?
function M.active_palette()
  if not active_palette or not M.is_active() then
    return nil
  end
  return active_palette
end

--- 清空当前活动色板状态（进入纯组件模式或切走配色时调用）。
function M.clear_active()
  active_palette = nil
  active_opts = nil
  accent_index = nil
  active_border_base = nil
end

--- 运行用户 on_colors 钩子；若改了语义色但未手改 c.terminal，同步重建 terminal 16 色。
---@param palette table
---@param effective table
local function apply_on_colors(palette, effective)
  if type(effective.on_colors) ~= "function" then
    return
  end
  local orig_term = vim.deepcopy(palette.terminal)
  local ok, err = pcall(effective.on_colors, palette)
  if not ok then
    vim.notify("loong: on_colors 出错: " .. tostring(err), vim.log.levels.ERROR)
  elseif vim.deep_equal(palette.terminal, orig_term) then
    palette.terminal = require("loong.variants").build_terminal(palette, effective.background)
  end
end

--- 取指定变体的完整色板（包含 on_colors 改动与时辰点缀色）。
--- 若恰好是当前正在显示的变体，直接复用 active_palette；否则按当前配置现场解析。
---@param variant? string
---@return table
function M.palette_for(variant)
  local target = variant or active_variant or config.get().variant
  if active_palette and M.is_active() and target == active_variant then
    return active_palette
  end
  local effective, palette = M.resolve(target)
  apply_on_colors(palette, effective)
  local idx = require("loong.clock").index({ offset = effective.offset })
  require("loong.variants").apply_accent(palette, effective.accent, idx, palette.border_active)
  return palette
end

--- 计算生效配置：用户显式值 > 变体默认值 > 全局默认值。
---@param variant? string 本次渲染使用的变体（nil = 用 config.variant）
---@return table opts
---@return table palette
function M.resolve(variant)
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
  local opts = M.resolve(active_variant)
  return opts
end

--- 用户改 'background' 时，变体跟着切：light -> paper，dark -> 最近用过的深色变体。
---@param bg string
---@return string
local function variant_for_background(bg)
  if bg == "light" then
    return "paper"
  end
  return last_dark_variant or "default"
end

--- 把变体声明的 'background' 同步给 Neovim。
--- 不能在 load 期间直接写：改 'background' 会让 Neovim 重入 colors/loong.lua，
--- 重入里再写就会把 colors_name 清空、主题整个掉回 Neovim 默认色。
--- 所以等本次 sourcing 结束、回调栈退出后再写；重入的那次 load 会从
--- last_background 认出这是背景切换，按新背景选变体并收敛，不会来回弹。
---@param want? string "light" | "dark"
local function sync_background(want)
  if not want or want == vim.o.background then
    return
  end
  vim.schedule(function()
    if syncing_background or want == vim.o.background then
      return
    end
    if not M.is_active() then
      return -- 已经切到别的配色，不要抢 'background'
    end
    syncing_background = true
    local ok, err = pcall(function()
      vim.o.background = want
    end)
    syncing_background = false
    if not ok then
      vim.notify("loong: 设置 background 失败: " .. tostring(err), vim.log.levels.ERROR)
    end
  end)
end

--- 时辰跨档后只重算并应用点缀色；其它配置 / 高亮不动。
--- 若组件层正在联动 loong 色板，同步刷新组件点缀色。
---@param on_accent? fun(palette: table, opts: table)
function M.refresh_accent(on_accent)
  if not active_palette or not active_opts then
    return
  end
  if active_opts.accent ~= "shichen" then
    return
  end
  if not M.is_active() then
    return
  end
  local index = require("loong.clock").index({ offset = active_opts.offset })
  if index == accent_index then
    return
  end
  accent_index = index
  local variants = require("loong.variants")
  variants.apply_accent(active_palette, active_opts.accent, index, active_border_base)
  require("loong.highlights").set_accent(active_palette)
  if type(on_accent) == "function" then
    on_accent(active_palette, active_opts)
  end
end

--- 撤掉时辰跨档监听（切到 components 模式或不再使用 loong 配色时）。
function M.stop_accent_watch()
  pcall(vim.api.nvim_del_augroup_by_name, "loong_accent")
end

--- 加载 loong 配色层（不含 UI 组件）。
---@param transient_variant? string 仅本次渲染使用的变体，不写入持久配置
---@param on_accent? fun(palette: table, opts: table) 时辰跨档时的回调（用于联动组件）
---@return table effective 生效配置
---@return table palette 生效色板
function M.load(transient_variant, on_accent)
  vim.o.termguicolors = true

  -- 用户改 'background' 会让 Neovim 重入本函数。此时按新背景选变体（light -> paper，
  -- dark -> 上次的深色变体），并且不要再把 background 改回去。
  local bg_changed = last_background ~= nil and vim.o.background ~= last_background
  local effective, palette
  if bg_changed then
    local target = variant_for_background(vim.o.background)
    effective, palette = M.resolve(target)
    effective.variant = target
  else
    effective, palette = M.resolve(transient_variant)
    -- 手动重载（:Loong reload / require("loong").load()）时 variant 来自持久配置。
    -- 若它声明的背景与用户当前的 'background' 不一致，按当前背景选变体；否则
    -- `:set background=light` 之后一次重载就会把主题顶回深色（并顺手改回 background）。
    if transient_variant == nil and (effective.background or "dark") ~= vim.o.background then
      local target = variant_for_background(vim.o.background)
      effective, palette = M.resolve(target)
      effective.variant = target
    end
  end
  local variant = effective.variant
  active_variant = variant

  vim.cmd("hi clear")
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end

  if variant == nil or variant == "default" then
    vim.g.colors_name = "loong"
  else
    vim.g.colors_name = "loong-" .. variant
  end

  apply_on_colors(palette, effective)
  -- on_colors 可能改了 red_bright / cyan / gold 等，按改后的值重算点缀色。
  -- base_border 记下变体原本的框色，跨时辰刷新时才能还原。
  local base_border = palette.border_active
  local accent_idx = require("loong.clock").index({ offset = effective.offset })
  require("loong.variants").apply_accent(palette, effective.accent, accent_idx, base_border)
  active_palette = palette
  active_opts = effective
  active_border_base = base_border
  accent_index = accent_idx

  require("loong.highlights").apply(effective, palette)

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

  -- 时辰跨档：切回 Neovim、空闲、回到终端/插入时都检查一次，只在换档时局部改点缀色。
  -- CursorHold 在 insert / Terminal Mode 不触发，而 agent 用户常年待在 terminal 里，
  -- 所以补 CursorHoldI / TermEnter / BufEnter，跨过时辰才能自动换色（仍然不用定时器）。
  local accent_group = vim.api.nvim_create_augroup("loong_accent", { clear = true })
  vim.api.nvim_create_autocmd(
    { "FocusGained", "VimResume", "CursorHold", "CursorHoldI", "TermEnter", "BufEnter" },
    {
      group = accent_group,
      callback = function()
        M.refresh_accent(on_accent)
      end,
    }
  )

  -- 记下这次生效的背景 / 深色变体，供下一次背景切换认变体。
  last_background = vim.o.background
  if effective.background ~= "light" then
    last_dark_variant = variant
  end
  -- 深色变体没有显式声明背景，按 dark 处理。只有「变体自带背景」（paper = light）
  -- 或显式加载深色变体时才同步，且不在用户刚改背景的那次重入里改回去。
  if not bg_changed then
    sync_background(effective.background or "dark")
  end

  return effective, palette
end

return M
