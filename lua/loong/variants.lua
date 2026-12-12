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
      blue = "#5FA6CC",
      info = "#1F9BC6",
      rose = "#C98375",
    },
    opts = {
      dim_inactive = false, -- 高对比下不压暗，保持 pane 清晰
      bold_keywords = true,
    },
  },
}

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
  -- terminal 数组在 base 里是按默认值快照的，覆盖后需重建
  palette.terminal = {
    palette.bg, -- 0 黑
    palette.red, -- 1 红
    palette.green, -- 2 绿
    palette.ochre, -- 3 黄
    palette.blue_deep, -- 4 蓝
    palette.purple, -- 5 品红
    palette.cyan, -- 6 青
    palette.fg_cool, -- 7 白
    palette.muted2, -- 8 亮黑
    palette.red_bright, -- 9 亮红
    palette.green_bright, -- 10 亮绿
    palette.amber, -- 11 亮黄
    palette.blue, -- 12 亮蓝
    palette.rose, -- 13 亮品红
    palette.green_bright, -- 14 亮青
    palette.fg, -- 15 亮白
  }
  local opts = def.opts or {}
  return palette, opts
end

--- 加载某个变体。只切换 variant，不重置用户 config。
---@param name? string 变体名，nil = 默认
function M.load(name)
  name = name or "default"
  local cfg = require("loong.config")
  cfg.set("variant", name)
  require("loong").load()
end

return M
