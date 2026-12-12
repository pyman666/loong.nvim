# loong.nvim 设计计划

一个黑底、中国古典红为主色的 Neovim 主题。名字取自「龙」，视觉锚点是启动页的盘龙 logo、
红色 pane 边框，以及克制的中国古典色语法高亮。

---

## 1. 项目定位

- **不是**把整屏刷成红色。正文保持暖白，红色只做品牌和结构强调。
- 黑底（墨色）为主，红（银朱/赤/夕阳红）为魂，金（缃色/琥珀黄）为点缀，
  再用少量青、绿、蓝承担语义色，保证 diagnostics 和代码高亮可读。
- 同时统一 Neovim 的「壳」：浮窗边框、split 分隔线、状态栏、bufferline、
  启动页、picker / which-key 等插件高亮。

## 2. 设计原则

1. **红是点睛，不是底色**：高饱和银朱只给光标 + 聚焦 pane 圆角框；关键字走绛紫，
   把红让给错误。结构边框用低饱和暗胭脂，安静退到背景。
2. **语义色不能丢**：Error=夕阳红，Warn=琥珀黄，Info=石青，Hint=蓝绿，Add=绿。
3. **结构色统一**：所有边框/分隔线走同一个 `WinSeparator`，所有浮窗走 `FloatBorder`。
4. **低饱和优先**：长时间编码的背景/次要文字用低饱和；高饱和只给焦点。
5. **可开关**：透明背景、边框样式、矩形框、斜体注释都做成 option，不写死。
6. **留白透气**：克制用红才有留白感；红一多，留白就被吃掉了。

## 3. 色彩系统（中国古典色）

### 3.1 基础色板

| 角色 | 中文名 | HEX | 用途 |
|---|---|---|---|
| 主背景 | 墨 | `#0B0B0D` | Normal 背景 |
| 次背景 | 玄 | `#141216` | 非活动窗口、winbar、tabline |
| 浮窗/菜单 | 黛 | `#1D1B22` | NormalFloat、Pmenu、StatusLine |
| 深一档 | 黛 | `#26232B` | DiagnosticVirtualText、次要浮窗 |
| 缝隙 | 缝 | `#08080A` | NormalNC、gutter |
| 选中/Visual | 黛青 | `#23282B` / `#2E3A40` | Visual、PmenuSel、LspReference |
| 结构边框 | 暗胭脂 | `#5E272C` | WinSeparator、FloatBorder |
| 更暗缝边 | 暗胭脂 | `#3E1E22` | 非活动 / 留白 |
| 主强调 | 银朱 | `#F43E06` | 光标、活动 pane 边框 |
| 错误 | 夕阳红 | `#DE2A18` | DiagnosticError、删除 |
| 插入/警示红 | 朱红 | `#FF4C00` | 插入模式、强提示 |
| 暗红装饰 | 胭脂 | `#9D2933` | 次级红、装饰 |
| 警告/数字 | 琥珀黄 | `#FEBA07` | Warning、Number、Boolean |
| 函数/常量 | 缃色 | `#F0C239` | Function、常量 |
| 柔金 | 金 | `#EACD76` | Special、标题点缀 |
| 黄栌 | 黄栌 | `#E29C45` | 调试、辅助强调 |
| 字符串 | 竹青 | `#789262` | String |
| 亮绿 | 松花 | `#BCE672` | 插入模式、diff 前景 |
| diff add | 薄荷绿 | `#207F4C` | GitSignsAdd、Added |
| hint/cyan | 蓝绿 | `#12A182` | DiagnosticHint |
| info | 石青 | `#1685A9` | DiagnosticInfo |
| 类型 | 群青 | `#4C8DAE` | Type、StorageClass |
| 蓝 | 靛青 | `#177CB0` | 链接、信息补充 |
| 关键字/紫调 | 绛紫 | `#B06A80` | Keyword、PreProc、Macro（对墨底 4.89:1） |
| 注释/次要 | 苍 | `#75878A` | Comment（斜体）、secondary text |
| 更暗次要 | 苍 | `#4A464E` | LineNr、NonText |
| 正文 | 缟 | `#EDE6DA` | Normal fg |
| 运算符 | 檀 | `#B36D61` | Operator |
| 冷白标点 | 月白 | `#D6E4E5` | Delimiter、标点 |

### 3.2 语义映射

| 语法/UI | 颜色 |
|---|---|
| 正文 | 缟 `#EDE6DA` |
| 注释 | 苍 `#75878A`，斜体 |
| 关键字 / 条件 / 重复 | 绛紫 `#B06A80`（把红让给错误/点睛） |
| 函数 | 缃色 `#F0C239` |
| 类型 / 存储类 | 群青 `#4C8DAE` |
| 字符串 | 竹青 `#789262` |
| 数字 / 布尔 / 常量 | 琥珀黄 `#FEBA07` |
| 运算符 | 檀 `#B36D61` |
| 标点 / 分隔符 | 月白 `#D6E4E5` |
| PreProc / Macro | 绛紫 `#B06A80` |
| 错误 | 夕阳红 `#DE2A18` |
| 警告 | 琥珀黄 `#FEBA07` |
| 信息 | 石青 `#1685A9` |
| Hint | 蓝绿 `#12A182` |
| 结构边框 / 分隔线 | 暗胭脂 `#5E272C`，安静退后 |
| 聚焦 pane 圆角框 | 银朱 `#F43E06`（唯一的活动点睛） |

### 3.3 终端 ANSI

一并定义 `terminal_color_0..15`，让 terminal buffer 里的 agent CLI / shell 配色
跟编辑器一致：黑=墨、红=赤/银朱、绿=竹青、黄=黄栌、蓝=靛青、品红=绛紫、青=蓝绿、白=缟。

## 4. 边框与 gap

目标观感：聚焦 pane 有一圈完整的圆角矩形红框（银朱点睛），结构分隔线用暗胭脂退后，
整体有留白感。

### 4.1 两种边框（可同时开）

- **分隔线 `border = "lattice"`**（原生）：`fillchars` 设盒线字符
  `vert ┃ / horiz ━ / verthoriz ╋ …`，走 `WinSeparator`（暗胭脂）。这是两窗之间的
  **一条线**，受限于 Neovim split 固定 1 格，画不出完整矩形。
- **矩形框 `pane_frame = true`**（默认，`lua/loong/winsep.lua`）：借鉴
  colorful-winsep.nvim —— 用 `nvim_open_win` 开若干 `relative="editor"` 的透明浮窗
  （style=minimal / border=none / focusable=false / mouse=false / zindex=50），在
  scratch buffer 里填 box-drawing 字符，沿**聚焦 pane** 画圆角框（银朱）。
  原生实现、无依赖。默认 `pane_frame_edges = "screen"` 贴屏幕边缘也画，保证聚焦
  pane 的框完整可见（贴边那一侧落在最外一圈 gutter / 内容上）；改成 `"shared"`
  只画真实窗间分隔线、贴屏幕边不画，更克制但框可能不完整。
  浮窗不算 pane，单窗口或只有浮窗时不画。切聚焦跟随。

其它：
- **浮窗**：`vim.o.winborder = "rounded"`，配合 `FloatBorder` / `FloatTitle`。
- **非活动压暗**：`NormalNC` 用更暗的玄色，焦点 pane 自然浮出。
- **内侧留白**：gutter（number/signcolumn）让边框不贴代码。

### 4.2 做不到的（原生限制）

- split 之间固定 1 格，没有真多格 gap；`winpadding` 仍是 draft PR。
- 屏幕**最外沿**无外框：默认 `pane_frame_edges = "screen"` 贴边那一侧钳到屏幕内画，
  会落在最外一圈 gutter / 内容上（或被 statusline 遮住）；
  `"shared"` 只画窗间分隔线、贴边那一侧不画，更克制但框可能不完整。
- 真多格 gap 需 padding window（no-neck-pain 那类），侵入性强，v1 不做。

### 4.3 样式（option）

- `border = "lattice"`（默认）：暗胭脂盒线分隔。
- `border = "gap"`：分隔格用空格 + 暗胭脂背景，视觉留白。
- `border = "none"`：不覆盖 `fillchars`（切回时会还原主题改过的分隔字符），
  配 `pane_frame` 只用矩形框。
- `pane_frame = true`（默认）：聚焦 pane 圆角矩形，`:Loong pane_frame` 开关。
- `pane_frame_edges = "screen"`（默认）| `"shared"`：矩形框是否贴屏幕边缘。

## 5. 范围

### v1（本次先做）

- [x] `colors/loong.lua` + `:colorscheme loong`
- [x] 基础 UI 高亮（Normal/Float/Cursor/LineNr/Visual/Search/Pmenu/StatusLine/WinBar/TabLine）
- [x] 基础语法 + treesitter 链接 + LSP semantic token 链接
- [x] diagnostics / diff / gitsigns
- [x] `winborder` + `WinSeparator` 红色盒线网格
- [x] terminal ANSI 16 色
- [x] dashboard header 红色 + 按钮/标题高亮
- [x] which-key / lazy 基础高亮
- [x] lualine 主题文件

### v2（后续）

- [x] `:Loong` 命令：变体切换、透明/斜体/加粗开关、边框样式切换（`lua/loong/command.lua`）
- [x] `loong-blade` 高对比变体（`lua/loong/variants.lua` + `colors/loong-blade.lua`）
- [ ] picker（snacks）/ noice / notify / trouble / bufferline 精修（已有基础组，待观感微调）
- [x] `:help loong` 文档（`doc/loong.txt`）
- [x] 活动 pane 边框高亮（原生 `winhighlight` 实现，`lua/loong/borders.lua`）
- [x] 聚焦 pane 圆角矩形框（原生浮窗实现，借鉴 colorful-winsep，`lua/loong/winsep.lua`）
- [x] 配色重构：红降级为点睛（边框改暗胭脂、关键字迁绛紫、Visual/选中去红）
- [ ] 真 gap 方案评估（padding window）

## 6. 文件结构

```
colors/loong.lua              -- `:colorscheme loong` 入口
colors/loong-blade.lua        -- `:colorscheme loong-blade` 高对比变体入口
lua/loong/init.lua            -- load 入口、装配 palette/高亮/边框/命令
lua/loong/config.lua          -- 配置状态（setup/get/set）
lua/loong/palette.lua         -- 中国古典色板（唯一色源）
lua/loong/variants.lua        -- 变体定义（default / blade）
lua/loong/highlights.lua      -- 基础/语法/LSP/diagnostics/插件高亮
lua/loong/borders.lua         -- winborder + fillchars + WinSeparator + 活动分隔线
lua/loong/winsep.lua          -- 聚焦 pane 圆角矩形框（原生浮窗，借鉴 colorful-winsep）
lua/loong/command.lua         -- `:Loong` 运行时控制
lua/loong/lualine.lua         -- lualine 主题构造器（给两个变体复用）
lua/lualine/themes/loong.lua  -- lualine 主题（跟随当前变体）
lua/lualine/themes/loong-blade.lua -- lualine 高对比变体
doc/loong.txt                 -- `:help loong`
plan.md                       -- 本文件
README.md                     -- 使用说明
```

## 7. 实现路线

1. **P1 骨架**：palette + colorscheme + 基础组，`:colorscheme loong` 能跑。
2. **P2 结构**：边框/浮窗/状态栏/菜单，确认 red pane 观感。
3. **P3 语法**：treesitter/LSP/diagnostics/diff，确保代码可读。
4. **P4 插件面**：dashboard、which-key、picker、noice、bufferline…
5. **P5 打磨**：变体、命令、文档、截图、QA。

## 8. 配置项（草案）

```lua
require("loong").setup({
  transparent = false,           -- true: Normal bg = NONE
  border = "lattice",            -- "lattice" | "gap" | "none"
  winborder = "rounded",         -- 浮窗边框
  italic_comments = true,
  bold_keywords = false,
  terminal_colors = true,
  dim_inactive = true,           -- NormalNC 压暗
  active_border = true,          -- 活动 pane 分隔线提亮
  pane_frame = true,             -- 聚焦 pane 圆角矩形
  pane_frame_edges = "screen",   -- "screen"（默认）| "shared"
  variant = "default",           -- "default" | "blade"
})
```

## 9. 验收 / QA

- `:colorscheme loong` 无报错。
- `:Inspect` 抽查 `Normal / Comment / @keyword / @function / DiagnosticError / WinSeparator`。
- 打开 terminal 跑一下 agent CLI，确认 ANSI 颜色不刺眼。
- `:vsplit` / `:split` 看红色盒线拐角是否正确。
- 深色/浅色终端背景都试一下（主题只保证 dark）。
- 对比度：正文对墨色 ≥ 12:1；注释 ≥ 4.5:1；红字尽量 ≥ 4.5:1。

## 10. 已知限制

- 只做 dark 变体（v1）。
- 真 gap 需要 padding window，v1 不做。
- 屏幕最外沿无外框。
- 插件高亮先覆盖常用项，冷门插件可能仍用默认色，后续按需补。
