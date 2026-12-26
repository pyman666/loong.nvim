-- loong.nvim 变体：在同一套高亮引擎上叠加不同的色板 / 配置
-- 用法：`require("loong.variants").load("blade")`
local M = {}

local base = require("loong.palette")

--- 各变体的色板覆盖 + 配置覆盖
M.definitions = {
  -- 默认变体：不加覆盖
  default = {},

  -- blade：高对比。更深的底、更亮的正文与红、注释提亮，非活动不压暗。
  blade = {
    palette = {
      bg = "#050507", -- 更黑的墨
      bg_alt = "#0D0C10",
      surface = "#16141B",
      surface2 = "#1F1C24",
      gutter = "#030304",
      fg = "#F6F0E6", -- 正文提亮
      fg_cool = "#E2EFF0",
      muted = "#9AA6A8", -- 注释提亮到 ≥ 4.5:1
      muted2 = "#6B6772",
      red = "#FF3B2E", -- 更亮的夕阳红
      red_bright = "#FF5A1F", -- 更亮的银朱
      border = "#E0383C",
      border_active = "#FF5A1F",
      gold = "#FFD24D",
      amber = "#FFC81E",
      green = "#8FB072",
      green_bright = "#D2F585",
      cyan = "#19C29D",
      cyan_bright = "#6FF2DA",
      blue = "#5FA6CC",
      info = "#1F9BC6",
      rose = "#C98375",
    },
    opts = {
      dim_inactive = false, -- 高对比下不压暗，保持 pane 清晰
      bold_keywords = true,
    },
  },

  -- paper：宣纸浅色。同一套语义，只换色板；所有前景对宣纸底 ≥ 4.5:1。
  -- 定位是「白天 / 投屏」用的浅色版，不是第二套设计。
  paper = {
    palette = {
      bg = "#F3EBDD", -- 宣纸
      bg_alt = "#E9DFCC", -- 素笺
      surface = "#E9DFCC", -- 素笺（浮窗/菜单）
      surface2 = "#DFD3BC", -- 素笺（深一档）
      gutter = "#E5D9C4", -- 缝
      selection = "#D8CCB6", -- 选中
      dousha = "#CFC0A8", -- 深一档选中

      border = "#9E6B4A", -- 赭石：结构边框
      border_dim = "#C9B79A", -- 更淡的缝边
      border_active = "#A83226", -- 朱砂：活动焦点（浅底上不用高饱和银朱）
      red = "#B23A2E", -- 夕阳红（压暗，浅底可读）
      red_bright = "#AD362A", -- 银朱（浅底版，cursor / 活动边框）
      red_deep = "#9D2933", -- 胭脂
      orange = "#B8451F", -- 朱红

      amber = "#8A5A00", -- 琥珀
      gold = "#786000", -- 缃
      gold_soft = "#6E5A20", -- 金
      ochre = "#8B5A1A", -- 黄栌

      green = "#3E6B45", -- 竹青
      green_bright = "#2E6B3B", -- 松花
      green_deep = "#1E6B45",
      cyan = "#13705E",
      cyan_bright = "#0F6B7A", -- 深碧青（宣纸上 ≥ 4.5:1，区别于 cyan）
      blue = "#2B5D80", -- 群青
      blue_deep = "#205A78", -- 靛青
      info = "#1F6680", -- 石青
      purple = "#8C4A5F", -- 绛紫

      fg = "#1B1A18", -- 墨
      fg_cool = "#24404A", -- 月白（浅底上压深）
      muted = "#566568", -- 苍
      muted2 = "#646058", -- 苍（更暗）
      rose = "#8B4A3F", -- 檀

      diff_add = "#D4E6D2",
      diff_change = "#EFE0B8",
      diff_delete = "#F0CFCA",
      diff_text = "#D5DEE8",
    },
    opts = {
      background = "light",
    },
  },
}

--- 十二时辰的点缀色（只换光标 / 活动 pane 框）。
--- 顺序 0=子 … 11=亥，与 `loong.clock` 一致；取当前变体自己的语义色。
M.shichen_accents = {
  "blue_deep", -- 子：深蓝
  "purple", -- 丑：紫
  "cyan", -- 寅：碧青
  "orange", -- 卯：朱橙
  "green_bright", -- 辰：柳绿
  "info", -- 巳：湖蓝
  "red_bright", -- 午：银朱
  "gold", -- 未：明黄
  "green", -- 申：竹青
  "blue", -- 酉：群青
  "rose", -- 戌：胭脂
  "gold_soft", -- 亥：月色
}

--- 取某个时辰的点缀色 key。`mode = "cinnabar"` 时固定银朱。
---@param mode? string "shichen"（默认）| "cinnabar"
---@param index? integer 0=子 … 11=亥
---@return string
function M.accent_key(mode, index)
  if mode == "cinnabar" then
    return "red_bright"
  end
  return M.shichen_accents[(index or 0) % 12 + 1] or "red_bright"
end

--- 把点缀色叠加到 palette（原地修改）：accent / border_active。
--- 午（银朱）用各变体自己的 border_active（保持旧观感）；其他时辰两者同色。
--- `base_border` 是变体原本的 border_active：跨时辰局部刷新时靠它还原，
--- 否则从别的时辰切回午时会残留上一个时辰的框色。
---@param palette table
---@param mode? string
---@param index? integer
---@param base_border? string
---@return table
function M.apply_accent(palette, mode, index, base_border)
  local key = M.accent_key(mode, index)
  local accent = palette[key] or palette.red_bright
  if not accent then
    return palette
  end
  palette.accent = accent
  if key ~= "red_bright" then
    palette.border_active = accent
  elseif base_border then
    palette.border_active = base_border
  end
  return palette
end

--- 根据色板与深浅背景构造 terminal_color_0..15（供 resolve 与 on_colors 后重建共用）。
---@param palette table
---@param background? string "light" | "dark"
---@return string[]
function M.build_terminal(palette, background)
  -- 浅色变体（paper）里 ANSI 0 号「黑」必须换成正文的深墨，否则 terminal 里黑字看不见。
  if background == "light" then
    return {
      palette.fg, -- 0 黑（深墨）
      palette.red, -- 1 红
      palette.green, -- 2 绿
      palette.ochre, -- 3 黄
      palette.blue_deep, -- 4 蓝
      palette.purple, -- 5 品红
      palette.cyan, -- 6 青
      palette.bg_alt, -- 7 白（素笺，浅底上偏暗）
      palette.muted, -- 8 亮黑
      palette.red_bright, -- 9 亮红
      palette.green_bright, -- 10 亮绿
      palette.amber, -- 11 亮黄
      palette.blue, -- 12 亮蓝
      palette.rose, -- 13 亮品红
      palette.cyan_bright, -- 14 亮青
      palette.bg, -- 15 亮白（宣纸）
    }
  end
  return {
    palette.bg, -- 0 黑
    palette.red, -- 1 红
    palette.green, -- 2 绿
    palette.ochre, -- 3 黄
    palette.blue_deep, -- 4 蓝
    palette.purple, -- 5 品红
    palette.cyan, -- 6 青
    palette.fg_cool, -- 7 白
    palette.muted, -- 8 亮黑
    palette.red_bright, -- 9 亮红
    palette.green_bright, -- 10 亮绿
    palette.amber, -- 11 亮黄
    palette.blue, -- 12 亮蓝
    palette.rose, -- 13 亮品红
    palette.cyan_bright, -- 14 亮青
    palette.fg, -- 15 亮白
  }
end

--- 计算某个变体最终的 palette + config
---@param name? string
---@return table palette
---@return table opts
function M.resolve(name)
  local def = M.definitions[name or "default"]
  if not def then
    error(("loong: 未知变体 %q"):format(tostring(name)))
  end
  local palette = vim.tbl_deep_extend("force", vim.deepcopy(base), def.palette or {})
  local opts = vim.deepcopy(def.opts or {})
  palette.terminal = M.build_terminal(palette, opts.background)
  -- 时辰点缀（accent / border_active）不在这里叠加：它要等 on_colors 之后再算，
  -- 由 `require("loong").load()` 调 `M.apply_accent()` 应用，terminal 的亮红不受影响。
  return palette, opts
end

--- 加载某个变体。切换 variant 并显式按目标变体渲染（即使深浅背景与当前不同）。
---@param name? string 变体名，nil = 默认
function M.load(name)
  name = name or "default"
  if not M.definitions[name] then
    error(("loong: 未知变体 %q"):format(tostring(name)))
  end
  local cfg = require("loong.config")
  cfg.set("variant", name)
  require("loong").load({ variant = name })
end

return M
