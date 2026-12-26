-- loong.nvim 调色板：中国古典色
-- 语义键 -> HEX，中文名写在注释里。全项目只在这里改色。
--
-- 分配原则（红是点睛，不是底色）：
--   * 高饱和银朱 `red_bright` = 唯一的「点睛红」，只给光标 + 活动 pane 边框焦点。
--   * 结构边框用低饱和暗胭脂 `border`，安静地退到背景，不抢正文。
--   * 关键字从红迁到绛紫，把红让出来；青/蓝/金/绿各自承担语义。
local M = {
  -- 墨色系（背景）
  bg = "#0B0B0D", -- 墨
  bg_alt = "#141216", -- 玄
  surface = "#1D1B22", -- 黛
  surface2 = "#26232B", -- 黛（亮一档）
  gutter = "#08080A", -- 更暗的缝
  selection = "#23282B", -- 黛青调，Visual（不再泛红）
  dousha = "#2E3A40", -- 深黛青，选中菜单（不再泛红）

  -- 红色系（银朱 = 点睛，其余皆低饱和）
  border = "#5E272C", -- 暗胭脂：结构边框，安静
  border_dim = "#3E1E22", -- 更暗的缝边：非活动/留白
  red = "#F0432A", -- 夕阳红：仅 Error 语义（对墨底 5.19:1，过自己的 4.5 门槛）
  red_bright = "#F43E06", -- 银朱：cursor / 活动边框
  red_deep = "#9D2933", -- 胭脂：少量装饰
  orange = "#FF4C00", -- 朱红：强提示

  -- 金 / 黄
  amber = "#FEBA07", -- 琥珀黄
  gold = "#F0C239", -- 缃色
  gold_soft = "#EACD76", -- 金
  ochre = "#E29C45", -- 黄栌

  -- 绿 / 青 / 蓝
  green = "#789262", -- 竹青
  green_bright = "#BCE672", -- 松花
  green_deep = "#207F4C", -- 薄荷绿
  cyan = "#12A182", -- 蓝绿
  cyan_bright = "#5CE0C8", -- 碧玉（终端亮青，区别于松花）
  blue = "#4C8DAE", -- 群青
  blue_deep = "#177CB0", -- 靛青
  info = "#1685A9", -- 石青
  purple = "#B06A80", -- 绛紫（关键字主色，对墨底 4.89:1 ≥ 4.5）

  -- 中性
  fg = "#EDE6DA", -- 缟
  fg_cool = "#D6E4E5", -- 月白
  muted = "#75878A", -- 苍
  muted2 = "#4A464E", -- 苍（更暗）
  rose = "#B36D61", -- 檀

  -- diff 背景
  diff_add = "#16301F",
  diff_change = "#332B12",
  diff_delete = "#3A1517",
  diff_text = "#2A3A4A",
}

-- 活动焦点与时辰点缀默认同源银朱；`:Loong accent` 只覆盖 accent / border_active（光标 / 活动框），
-- logo、印章、错误红等语义色不动。
M.border_active = M.red_bright
M.accent = M.red_bright

-- terminal_color_0..15
M.terminal = {
  M.bg, -- 0 黑（墨）
  M.red, -- 1 红（夕阳红）
  M.green, -- 2 绿（竹青）
  M.ochre, -- 3 黄（黄栌）
  M.blue_deep, -- 4 蓝（靛青）
  M.purple, -- 5 品红（绛紫）
  M.cyan, -- 6 青（蓝绿）
  M.fg_cool, -- 7 白（月白）
  M.muted, -- 8 亮黑（苍，保证 agent CLI dim 文本可读）
  M.red_bright, -- 9 亮红（银朱）
  M.green_bright, -- 10 亮绿（松花）
  M.amber, -- 11 亮黄（琥珀黄）
  M.blue, -- 12 亮蓝（群青）
  M.rose, -- 13 亮品红（檀）
  M.cyan_bright, -- 14 亮青（碧玉）
  M.fg, -- 15 亮白（缟）
}

return M
