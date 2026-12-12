-- loong.nvim 边框：浮窗 winborder + split 盒线 + WinSeparator
local base_palette = require("loong.palette")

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

-- 留白风格：分隔格用空格，靠背景色形成「gap」
local GAP = {
  vert = " ",
  vertleft = " ",
  vertright = " ",
  horiz = " ",
  horizup = " ",
  horizdown = " ",
  verthoriz = " ",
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

local function encode(map)
  local out = {}
  for k, v in pairs(map) do
    out[#out + 1] = k .. ":" .. v
  end
  return table.concat(out, ",")
end

-- 活动 pane 边框：用 window-local `winhighlight` 把分隔线映射到更亮的银朱。
-- 原生无插件实现；只动 WinSeparator/VertSplit，保留用户其它 winhighlight 项。
local ACTIVE_KEYS = { "WinSeparator", "VertSplit" }
local ACTIVE_GROUP = "LoongWinSepActive"

local function set_win_sep(win, active, opts)
  local cur = vim.api.nvim_get_option_value("winhighlight", { win = win })
  local map = parse(cur)
  for _, key in ipairs(ACTIVE_KEYS) do
    -- 非活动窗口显式映射回默认组，避免依赖空值清除
    map[key] = active and ACTIVE_GROUP or key
  end
  vim.api.nvim_set_option_value("winhighlight", encode(map), { win = win })
end

local function update_active(opts)
  if not opts.active_border then
    return
  end
  local cur = vim.api.nvim_get_current_win()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      set_win_sep(win, win == cur, opts)
    end
  end
end

local function setup_autocmd(opts)
  local group = vim.api.nvim_create_augroup("LoongActiveBorder", { clear = true })
  vim.api.nvim_create_autocmd({ "WinEnter", "VimEnter" }, {
    group = group,
    callback = function()
      update_active(opts)
    end,
  })
end

function M.apply(opts, palette)
  opts = opts or {}
  local p = palette or base_palette
  vim.o.winborder = opts.winborder or "rounded"

  local style = opts.border or "lattice"
  if style == "none" then
    return
  end

  local chars = style == "gap" and GAP or LATTICE
  local map = parse(vim.api.nvim_get_option_value("fillchars", {}))
  for k, v in pairs(chars) do
    map[k] = v
  end
  vim.o.fillchars = encode(map)

  if style == "gap" then
    -- 实心红条，视觉上是一条红色留白
    vim.api.nvim_set_hl(0, "WinSeparator", { fg = p.border, bg = p.border })
  else
    vim.api.nvim_set_hl(0, "WinSeparator", {
      fg = p.border,
      bg = opts.transparent and "NONE" or p.bg,
    })
  end
  vim.api.nvim_set_hl(0, "VertSplit", { link = "WinSeparator" })

  -- 活动 pane 用更亮的银朱边框
  vim.api.nvim_set_hl(0, ACTIVE_GROUP, {
    fg = p.border_active,
    bg = opts.transparent and "NONE" or p.bg,
  })

  setup_autocmd(opts)
  -- 首次加载时立即应用一次
  vim.schedule(function()
    update_active(opts)
  end)
end

return M
