-- loong.nvim 边框：浮窗 winborder + split 盒线 + WinSeparator
local M = {}

-- 0.12 的盒线字符：带拐角，能画出 pane 网格
local LATTICE = {
  vert = "┃",
  vertleft = "┫",
  vertright = "┣",
  horiz = "━",
  horizup = "┻",
  horizdown = "┳",
  verthoriz = "╋",
}

-- 回纹：双线方正，角与交汇更像回纹边框
local MEANDER = {
  vert = "║",
  vertleft = "╣",
  vertright = "╠",
  horiz = "═",
  horizup = "╩",
  horizdown = "╦",
  verthoriz = "╬",
}

-- 冰裂纹：断续线，读起来是冰面裂纹而不是实木格栅。
-- Box Drawing 里没有虚线拐角，所以竖向用 ┊、横向用 ┄，交汇处只能退成 ┼。
local ICE = {
  vert = "┊",
  vertleft = "┊",
  vertright = "┊",
  horiz = "┄",
  horizup = "┄",
  horizdown = "┄",
  verthoriz = "┼",
}

-- 留白风格：分隔格铺满颜色形成「gap」
-- 字符格是 8x16（宽:高 = 1:2），整格铺满时横条会比竖条粗一倍，所以竖边用
-- 整块 █、横边用半块 ▄，两者都占 8px，横竖一样粗。
local GAP = {
  vert = "█",
  vertleft = "█",
  vertright = "█",
  horiz = "▄",
  horizup = "█",
  horizdown = "█",
  verthoriz = "█",
}

local THEME_FILLKEYS = {
  "vert", "vertleft", "vertright", "horiz", "horizup", "horizdown", "verthoriz",
}

local function parse(s)
  local map = {}
  for item in tostring(s or ""):gmatch("[^,]+") do
    local k, v = item:match("^([^:]+):(.*)$")
    if k then
      map[k] = v
    end
  end
  return map
end

-- 0.12 之前的 'fillchars' 只认 vert / vertleft / vertright / horiz，
-- 写入 horizup / horizdown / verthoriz 会直接报 E474。目标版本是 0.12+，
-- 但在旧版本上仍要让 `:colorscheme loong` 能加载（降级成只有竖线和横线）。
local LEGACY_FILLKEYS = { vert = true, vertleft = true, vertright = true, horiz = true }

local function supported(chars)
  if vim.fn.has("nvim-0.12") == 1 then
    return chars
  end
  local out = {}
  for k, v in pairs(chars) do
    if LEGACY_FILLKEYS[k] then
      out[k] = v
    end
  end
  return out
end

local function encode(map)
  local out = {}
  for k, v in pairs(map) do
    out[#out + 1] = k .. ":" .. v
  end
  return table.concat(out, ",")
end

-- 第一次改 fillchars 前保存原值，`border = "none"` 时能精确还原我们改过的键，
-- 同时保留 LazyVim 等设置的 eob / fold / diff 等其它字段。
local saved_fillchars = nil
-- 'winborder' 是全局选项：切到别的配色时要还原用户原来的值。
local saved_winborder = nil

local function apply_fillchars(chars)
  local cur = vim.api.nvim_get_option_value("fillchars", {})
  if saved_fillchars == nil then
    saved_fillchars = cur
  end
  local map = parse(cur)
  for k, v in pairs(supported(chars)) do
    map[k] = v
  end
  vim.o.fillchars = encode(map)
end

local function restore_fillchars()
  if saved_fillchars == nil then
    return
  end
  local map = parse(vim.api.nvim_get_option_value("fillchars", {}))
  local saved = parse(saved_fillchars)
  for _, key in ipairs(THEME_FILLKEYS) do
    map[key] = saved[key]
  end
  vim.o.fillchars = encode(map)
  saved_fillchars = nil
end

-- 活动 pane 边框：用 window-local `winhighlight` 把分隔线映射到更亮的银朱。
-- 原生无插件实现；只记录/还原 WinSeparator / VertSplit，保留用户其它 winhighlight 项。
local ACTIVE_KEYS = { "WinSeparator", "VertSplit" }
local ACTIVE_GROUP = "LoongWinSepActive"
local active_original = {} -- win -> { WinSeparator = value|nil, VertSplit = value|nil }

-- 当前生效的 opts。异步回调只读这里，避免旧一次 load 的闭包在切开关后
-- 把活动边框又贴回去。
local current = { active_border = false }

local function get_winhl(win)
  return vim.api.nvim_get_option_value("winhighlight", { win = win })
end

local function set_winhl(win, value)
  vim.api.nvim_set_option_value("winhighlight", value, { win = win })
end

local function capture_winhl(win)
  if active_original[win] == nil then
    local map = parse(get_winhl(win))
    local saved = {}
    for _, key in ipairs(ACTIVE_KEYS) do
      saved[key] = map[key]
    end
    active_original[win] = saved
  end
end

local function set_win_sep(win, active)
  if vim.api.nvim_win_get_config(win).relative ~= "" then
    return -- 浮窗没有分隔线
  end
  capture_winhl(win)
  local map = parse(get_winhl(win))
  local orig = active_original[win] or {}
  for _, key in ipairs(ACTIVE_KEYS) do
    if active then
      map[key] = ACTIVE_GROUP
    else
      map[key] = orig[key]
    end
  end
  local value = encode(map)
  if value ~= get_winhl(win) then
    set_winhl(win, value)
  end
end

--- 还原所有窗口的 WinSeparator / VertSplit 映射
local function restore_all()
  for win, orig in pairs(active_original) do
    if vim.api.nvim_win_is_valid(win) then
      local map = parse(get_winhl(win))
      for _, key in ipairs(ACTIVE_KEYS) do
        map[key] = orig[key]
      end
      set_winhl(win, encode(map))
    end
    active_original[win] = nil
  end
end

local function has_winborder()
  return vim.fn.exists("+winborder") == 1
end

local function restore_winborder()
  if saved_winborder ~= nil and has_winborder() then
    pcall(function()
      vim.o.winborder = saved_winborder
    end)
    saved_winborder = nil
  end
end

--- 切到别的配色或停用组件时把 loong 改过的全局状态还回去：fillchars 盒线、
--- 活动边框 winhighlight、'winborder'。高亮组由新配色自己的 `hi clear` 负责。
function M.restore()
  current = { active_border = false }
  pcall(vim.api.nvim_del_augroup_by_name, "LoongActiveBorder")
  restore_all()
  restore_fillchars()
  restore_winborder()
end

local function update_active()
  for win in pairs(active_original) do
    if not vim.api.nvim_win_is_valid(win) then
      active_original[win] = nil
    end
  end
  if not current.active_border then
    restore_all()
    return
  end
  local cur = vim.api.nvim_get_current_win()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      set_win_sep(win, win == cur)
    end
  end
end

local function setup_autocmd()
  local group = vim.api.nvim_create_augroup("LoongActiveBorder", { clear = true })
  if not current.active_border then
    restore_all()
    return
  end
  vim.api.nvim_create_autocmd(
    { "WinEnter", "WinNew", "WinClosed", "TabEnter", "VimEnter" },
    {
      group = group,
      callback = function()
        vim.schedule(update_active)
      end,
    }
  )
end

--- 只更新活动 pane 分隔线高亮（时辰换色或第三方配色切换时用，不动 fillchars / autocmd）。
--- palette ~= nil（theme 模式）：用 loong 点缀色；palette == nil（components 模式）：跟随当前 colorscheme。
---@param palette? table
---@param opts? table
function M.set_active(palette, opts)
  opts = opts or current or {}
  if palette then
    -- gap 是实心条：分隔线观感全由字符本身承担（竖 █ / 横 ▄），
    -- 背景必须跟其它风格一致，否则活动窗那一行会变成一条纯底色。
    local bg = opts.transparent and "NONE" or palette.bg
    vim.api.nvim_set_hl(0, ACTIVE_GROUP, { fg = palette.border_active, bg = bg })
    return
  end
  local spec = require("loong.util").resolve_theme_fg()
  if not spec.link then
    if opts.transparent then
      spec.bg = "NONE"
    else
      local sep = vim.api.nvim_get_hl(0, { name = "WinSeparator", link = false })
      if sep then
        if sep.bg ~= nil then
          spec.bg = sep.bg
        end
        if sep.ctermbg ~= nil then
          spec.ctermbg = sep.ctermbg
        end
      end
    end
  end
  vim.api.nvim_set_hl(0, ACTIVE_GROUP, spec)
end

---@param opts? table
---@param palette? table nil = 纯组件模式，不覆写当前 colorscheme 的 WinSeparator
function M.apply(opts, palette)
  opts = opts or {}
  current = opts
  if has_winborder() then
    if opts.winborder == false then
      restore_winborder()
    else
      if saved_winborder == nil then
        saved_winborder = vim.o.winborder
      end
      vim.o.winborder = opts.winborder or "rounded"
    end
  end

  local style = opts.border or "meander"
  if style == "none" then
    restore_fillchars()
  elseif style == "gap" then
    apply_fillchars(GAP)
  elseif style == "meander" then
    apply_fillchars(MEANDER)
  elseif style == "ice" then
    apply_fillchars(ICE)
  else
    apply_fillchars(LATTICE)
  end

  -- 仅 theme 模式（传入 palette）时设置 WinSeparator；纯组件模式保留用户当前 colorscheme 的分隔线色。
  if palette then
    vim.api.nvim_set_hl(0, "WinSeparator", {
      fg = palette.border,
      bg = opts.transparent and "NONE" or palette.bg,
    })
    vim.api.nvim_set_hl(0, "VertSplit", { link = "WinSeparator" })
  end

  -- 活动 pane 分隔线高亮（theme 用点缀色，components 跟随当前配色）
  M.set_active(palette, opts)

  setup_autocmd()
  -- 首次加载时立即应用一次
  vim.schedule(update_active)
end

return M
