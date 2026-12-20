-- loong.nvim 入口
local M = {}

M.palette = require("loong.palette")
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
-- ColorSchemePre 已经清理过、但之后没有一次成功的 load() 把它补回来。
-- `:colorscheme 不存在的名字` 会在发完 ColorSchemePre 后直接报错（E185 等），
-- ColorScheme 不再触发，界面还停在 loong 上却已经被收干净了。
local cleaned = false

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

--- 当前正在显示的色板（`load` 之后才有值）。返回的就是 highlights / 边框实际在用的
--- 那张表：已包含 `on_colors` 的改动与当前时辰的点缀色，重算拿不到这些。只读，
--- 要改色请用 `on_colors` 钩子，不要原地改这张表。
---@return table?
function M.active_palette()
  return active_palette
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

--- 时辰跨档后只重算并应用点缀色；其它配置 / 高亮不动。
--- 由 FocusGained / VimResume / CursorHold 触发，无定时器。
function M.refresh_accent()
  if not active_palette or not active_opts then
    return
  end
  local cfg = config.get()
  if cfg.accent ~= "shichen" then
    return
  end
  local name = tostring(vim.g.colors_name or "")
  if name ~= "loong" and not name:match("^loong%-") then
    return
  end
  local index = require("loong.clock").index()
  if index == accent_index then
    return
  end
  accent_index = index
  local variants = require("loong.variants")
  variants.apply_accent(active_palette, cfg.accent, index, active_border_base)
  require("loong.highlights").set_accent(active_palette)
  require("loong.borders").set_active(active_palette, active_opts)
  require("loong.winsep").set_hl(active_palette)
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
---
--- syncing_background 只是防御：正常路径下重入走 bg_changed 分支、根本不会调到这里，
--- 所以它不是必需；留着是为了「重入没有 last_background 差异」这种意外情况下不来回弹。
---@param want? string "light" | "dark"
local function sync_background(want)
  if not want or want == vim.o.background then
    return
  end
  vim.schedule(function()
    if syncing_background or want == vim.o.background then
      return
    end
    local name = tostring(vim.g.colors_name or "")
    if name ~= "loong" and not name:match("^loong%-") then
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

--- 切到别的配色时收掉 loong 留在界面上的东西：pane 边框、占位 winbar、
--- fillchars 盒线、活动边框 winhighlight。用 ColorSchemePre 在**新配色加载之前**
--- 清理，新配色自己设置的 fillchars / winborder 才不会被这里恢复的旧值覆盖。
--- 切回 loong 时也会先清一遍，再由 load() 重新应用。
--- `:colorscheme` 可能在这之后就失败（E185 / 配色文件中途报错）：那时界面还是 loong，
--- 清理却已经做了，所以 Pre 里补一次兜底检查。
local function watch_colorscheme()
  local group = vim.api.nvim_create_augroup("LoongColorscheme", { clear = true })
  vim.api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    callback = function()
      cleaned = true
      pcall(require("loong.winsep").teardown)
      pcall(require("loong.borders").restore)
      pcall(require("loong.logo").teardown)
      pcall(require("loong.lualine").teardown)
      -- 成功切走时 colors_name 已经是新配色，这里什么也不做；切回 loong 时 load()
      -- 已经把 cleaned 复位了。只有「清理了但没换成别的配色」才需要补回来。
      vim.schedule(function()
        if not cleaned then
          return
        end
        local name = tostring(vim.g.colors_name or "")
        if name == "loong" or name:match("^loong%-") then
          require("loong").load({ variant = require("loong").active() })
        end
        cleaned = false
      end)
    end,
  })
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

  -- 用户改 'background' 会让 Neovim 重入本函数。此时按新背景选变体（light -> paper，
  -- dark -> 上次的深色变体），并且不要再把 background 改回去。
  local bg_changed = last_background ~= nil and vim.o.background ~= last_background
  local effective, palette
  if bg_changed then
    local target = variant_for_background(vim.o.background)
    effective, palette = resolve(target)
    effective.variant = target
  else
    effective, palette = resolve(transient_variant)
    -- 手动重载（:Loong reload / require("loong").load()）时 variant 来自持久配置。
    -- 若它声明的背景与用户当前的 'background' 不一致，按当前背景选变体；否则
    -- `:set background=light` 之后一次重载就会把主题顶回深色（并顺手改回 background）。
    if transient_variant == nil and (effective.background or "dark") ~= vim.o.background then
      local target = variant_for_background(vim.o.background)
      effective, palette = resolve(target)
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

  if type(effective.on_colors) == "function" then
    local ok, err = pcall(effective.on_colors, palette)
    if not ok then
      vim.notify("loong: on_colors 出错: " .. tostring(err), vim.log.levels.ERROR)
    end
  end
  -- on_colors 可能改了 red_bright / cyan / gold 等，按改后的值重算点缀色。
  -- base_border 记下变体原本的框色，跨时辰刷新时才能还原。
  local base_border = palette.border_active
  local accent_idx = require("loong.clock").index()
  require("loong.variants").apply_accent(palette, effective.accent, accent_idx, base_border)
  active_palette = palette
  active_opts = effective
  active_border_base = base_border
  accent_index = accent_idx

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
  watch_colorscheme()

  -- 时辰跨档：切回 Neovim、空闲、回到终端/插入时都检查一次，只在换档时局部改点缀色。
  -- CursorHold 在 insert / Terminal Mode 不触发，而 agent 用户常年待在 terminal 里，
  -- 所以补 CursorHoldI / TermEnter / BufEnter，跨过时辰才能自动换色（仍然不用定时器）。
  local accent_group = vim.api.nvim_create_augroup("loong_accent", { clear = true })
  vim.api.nvim_create_autocmd(
    { "FocusGained", "VimResume", "CursorHold", "CursorHoldI", "TermEnter", "BufEnter" },
    {
      group = accent_group,
      callback = function()
        M.refresh_accent()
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

  -- 默认开启：盘龙 logo（snacks dashboard）与印章（lualine mode 段）。
  -- 都只在「用户没显式配」时生效，不覆盖用户自己的设置。
  pcall(require("loong.logo").apply_default)
  pcall(require("loong.lualine").apply_default)

  cleaned = false
  return config.get()
end

return M
