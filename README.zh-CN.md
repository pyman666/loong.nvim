# loong.nvim

[English](README.md) | **简体中文**

<div align="center">
  <img src="https://pbs.twimg.com/media/HZewQZGbwAAH-x_?format=png&name=large" alt="loong 效果图（一）" width="800" />
  <br /><br />
  <img src="https://pbs.twimg.com/media/HZewRWTbAAAf9Oh?format=jpg&name=large" alt="loong 效果图（二）" width="800" />
</div>

<div align="center">
  <img src="https://img.shields.io/badge/Neovim-0.12%2B-57A143?logo=neovim&logoColor=white" alt="Neovim" />
  <img src="https://img.shields.io/badge/Lua-%E2%9C%93-2C2D72?logo=lua&logoColor=white" alt="Lua" />
  <img src="https://img.shields.io/badge/Windows-%E2%9C%93-0078D4?logo=windows&logoColor=white" alt="Windows" />
  <img src="https://img.shields.io/badge/macOS-%E2%9C%93-000000?logo=apple&logoColor=white" alt="macOS" />
  <img src="https://img.shields.io/badge/Linux-%E2%9C%93-FCC624?logo=linux&logoColor=black" alt="Linux" />
  <img src="https://img.shields.io/badge/License-MIT-B91C1C?logo=opensourceinitiative&logoColor=white" alt="License: MIT" />
</div>

黑底 + 中国古典红的 Neovim 主题。**红是点睛，不是底色**：正文暖白（缟），
点睛色（默认银朱）只留给光标和聚焦 pane 的框，随时辰换色；结构边框用低饱和的
暗胭脂安静退后，关键字走绛紫，青/蓝/金各自承担语义 —— 留白透气，点睛色只在你聚焦
的地方亮一下。

## 色板

| 角色 | 中文名 | HEX |
|---|---|---|
| 主背景 | 墨 | `#0B0B0D` |
| 结构边框 | 暗胭脂 | `#5E272C` |
| 点睛（光标/活动框） | 银朱（默认） | `#F43E06` |
| 错误 | 夕阳红 | `#F0432A` |
| 关键字 | 绛紫 | `#B06A80` |
| 数字/警告 | 琥珀黄 | `#FEBA07` |
| 函数/标题 | 缃色 | `#F0C239` |
| 类型 | 群青 | `#4C8DAE` |
| 字符串 | 竹青 | `#789262` |
| 注释 | 苍 | `#75878A` |
| 正文 | 缟 | `#EDE6DA` |

点睛色会随当前时辰变化，见[时辰点缀](#时辰点缀)。

## 中国风元素

除了配色，loong 还默认带几处中国风细节：启动页的盘龙 logo、状态栏的中国时辰，
以及随时辰变化的点睛色。

### 盘龙 logo

loong 内置盘龙 ASCII 作为**默认** logo。加载时会自动把它设为 snacks.dashboard
的 `header`（已装 snacks 且你没显式设 header 时）——所以零配置就显示龙：

```lua
-- 什么都不用写；loong 自动把龙设为 snacks dashboard header
```

`require("loong.logo")` 留给手动用（自定义 dashboard、alpha 等）：

```lua
require("loong.logo").header()   -- 纯多行字符串
require("loong.logo").snacks()   -- snacks.dashboard header
```

header 颜色由主题的 `SnacksDashboardHeader`（银朱红，loong 的点睛红）负责。

### 中国时辰

状态栏最右侧默认显示当前时辰（两小时一档，如「申時」），固定按中国时区
（UTC+8）计算，与系统时区无关。**零配置就开**：loong 加载时会把 LazyVim 默认的
时钟（图标 + `HH:MM`）换成时辰，没有时间段的 lualine 则补一个。你自己配过
`sections.lualine_z` 就尊重你的配置（想去掉时辰设成别的或 `{}`）。

想精确到「初/正」（各一小时）：

```lua
opts = function(_, opts)
  opts.sections.lualine_z = { require("loong.lualine").clock({ half = true }) }
  return opts
end
```

`offset` 覆盖时区偏移（默认 `8`）。只要字符串：
`require("loong.clock").shichen_str()`。时辰两小时才变一次，不需要额外定时器。

### 时辰点缀

点睛色（光标 + 聚焦 pane 的框）跟着当前时辰换。**零配置默认开**
（`accent = "shichen"`），十二时辰各一色：

| 时辰 | 点缀色 | 时辰 | 点缀色 |
| :--- | :----- | :--- | :----- |
| 子   | 深蓝   | 午   | 银朱   |
| 丑   | 紫     | 未   | 明黄   |
| 寅   | 碧青   | 申   | 竹青   |
| 卯   | 朱橙   | 酉   | 群青   |
| 辰   | 柳绿   | 戌   | 胭脂   |
| 巳   | 湖蓝   | 亥   | 月色   |

只换点睛色，结构边框、diagnostics、语法色都不动。颜色在加载时按中国时区（UTC+8）
取当前时辰，切回 Neovim 或空闲时自动检查，跨档才换（无定时器）；`:Loong reload`
也会重取。想固定银朱：`accent = "cinnabar"` 或 `:Loong accent cinnabar`。

## 要求

- Neovim **0.12+**
  （split 盒线边框依赖 `fillchars` 的 `horiz / vertleft / vertright / verthoriz` 拐角支持，
  浮窗边框依赖 `winborder`）
- 全局状态栏：`vim.o.laststatus = 3`（LazyVim 默认已开）。只有全局状态栏才能把
  横向分隔线画成连续的盒线；否则只有竖线。

## 安装

lazy.nvim：

```lua
{
  "pyman666/loong.nvim",
  priority = 1000,
  lazy = false,
  config = function()
    require("loong").setup({}) -- 自动把配色应用成 loong，不用再 vim.cmd.colorscheme
  end,
}
```

`setup()` 会自己应用配色，所以不用再写 `vim.cmd.colorscheme("loong")`。
要加载某个变体，在 `setup` 里传，或用 `:colorscheme loong-blade` / `loong-paper`。

LazyVim：把上面的 spec 放进 `lua/plugins/`，并在 `lua/config/lazy.lua` 里把
`opts = { colorscheme = "loong" }` 指过来即可。

## 配置

```lua
require("loong").setup({
  transparent = false,        -- true: Normal bg = NONE
  border = "meander",         -- "meander" | "lattice" | "ice" | "gap" | "none"
  winborder = "rounded",      -- 浮窗边框：none/single/double/rounded/solid/shadow
  italic_comments = true,
  bold_keywords = false,
  styles = {                  -- 分组样式表，优先级高于上面两个旧开关
    comments  = { italic = true },
    keywords  = {},
    functions = {},
    variables = {},
  },
  terminal_colors = true,     -- 写入 terminal_color_0..15
  dim_inactive = true,        -- 非活动窗口背景压暗
  active_border = false,      -- 可选：活动 pane 分隔线改点缀色（默认关，分隔线一律用主题色）
  pane_frame = true,          -- 给聚焦 pane 画一圈框（原生浮窗实现）
  pane_frame_mode = "flash",  -- "flash" 焦点换过去亮约两秒后收（默认）| "always" 一直开 | "off" 不画
  pane_frame_edges = "screen", -- "screen" 贴屏幕边也画（默认，框完整）| "shared" 只画窗间分隔线
  frame_corner = "meander",   -- pane 框四角：meander（╔╗╚╝）| square（┌┐└┘）| round（╭╮╰╯）
  accent = "shichen",         -- 点缀色来源：shichen（随时辰，默认）| cinnabar（固定银朱）
  variant = "default",        -- "default" | "blade" | "paper"
  on_colors = function(c) end,        -- 在高亮生成前改生效色板
  on_highlights = function(hl, c) end, -- 改/覆盖高亮组
})
```

完整文档见 `:help loong`。

### pane 边框：分隔线 vs 矩形框

两种观感，可同时开：

- **`border = "meander"`**（默认，原生）：split 之间画双线回纹盒线（`║ ═ ╬`），是两窗之间
  的**分隔线**；`"lattice"` 为单线盒线（`┃ ━ ╋`），`"ice"` 换成断续线（`┊ ┄`）作冰裂纹。
  Neovim 的 split 固定只有 1 格，做不出完整矩形。
- **`pane_frame = true`**（默认）：借鉴 colorful-winsep.nvim，用 `nvim_open_win`
  沿**聚焦 pane** 画一圈框（银朱）。`frame_corner` 选形状：`"meander"`（默认，
  `╔╗╚╝` 回纹角）、`"square"`（`┌┐└┘` 方角）、`"round"`（`╭╮╰╯` 圆角）。
  `pane_frame_mode` 选亮多久：`"flash"`（默认）在焦点换过去时亮约两秒然后自动收掉；
  `"always"` 一直开着；`"off"` 等同 `pane_frame = false`。框只是「我在哪」的提示，
  默认的 flash 不占行、不动布局，收掉后什么都不挡。默认
  `pane_frame_edges = "screen"` 贴屏幕边也画，保证框完整可见（贴边那一侧会落在
  最外一圈 gutter/内容上）；改成 `"shared"` 则只画真实窗间分隔线、贴屏幕边不画
  （更克制但框可能不完整）。always 模式下顶边用 `winbar` 占一行，内容往下滚一行、
  不被压住；底边没有空行可用（Neovim 没有 winfooter，窗口高度又必须铺满屏幕），
  收进 pane 自己的最后一行，代价是压住那行内容。浮窗不算 pane，单窗口或只有浮窗
  时不画。

只想用矩形框、不要盒线的话：`border = "none"` + `pane_frame = true`。
`:Loong pane_frame` 可运行时开关。

### 边框样式

| 值 | 效果 |
|---|---|
| `"meander"`（默认） | `║ ═ ╠ ╣ ╩ ╦ ╬` 双线回纹盒线，split 拐角相连 |
| `"lattice"` | `┃ ━ ┫ ┣ ┻ ┳ ╋` 单线盒线，split 拐角相连 |
| `"ice"` | `┊ ┄` 断续线，像冰面裂纹；Box Drawing 没有虚线拐角，交汇处只能退成 `┼` |
| `"gap"` | `█ ▄` 实心条：竖边整块、横边半块（字符格是 1:2，不这样横条会粗一倍），像一条暗红留白 |
| `"none"` | 不覆盖 `fillchars`（切回时还原主题改过的分隔字符），分隔线仍使用主题色 |

> Neovim 的 split 之间固定只有 1 格，原生做不出真正多格 gap；屏幕最外沿也没有外框。
> v1 先做「1 格红色盒线 + 内侧 gutter」，详情见 `:help loong`。

## 变体

`loong`（默认）之外还有一个高对比变体 `loong-blade`：更黑的底、更亮的正文与红、
注释提亮到 ≥ 4.5:1，非活动 pane 不压暗、关键字加粗。

还有一个浅色变体 `loong-paper`（宣纸）：暖白纸底、墨色正文、朱砂点缀压暗，保证所有
文字色对纸底 ≥ 4.5:1。适合白天/投屏用；会自动把 `background` 切到 `light`。

自己切 `background` 也会跟着换变体：`:set background=light` 切到 `loong-paper`，
`:set background=dark` 回到上次用的深色变体（`loong` 或 `loong-blade`）。

```lua
vim.cmd.colorscheme("loong")        -- 默认（深色）
vim.cmd.colorscheme("loong-blade")  -- 高对比（深色）
vim.cmd.colorscheme("loong-paper")  -- 浅色（宣纸）
```

`:Loong transparent` 之类的开关会保持你当前正在看的变体。

## 定制

色板公开，并提供两个钩子，不用 fork：

```lua
require("loong").setup({
  on_colors = function(c)
    c.bg = "#0A0A0C"          -- 改生效色板（随变体）
  end,
  on_highlights = function(hl, c)
    hl.Comment = { fg = c.muted, italic = false }
    hl.MyPluginGroup = { fg = c.gold }
  end,
})
```

运行时读取当前色板：

```lua
local colors = require("loong.colors")
colors.red                -- 默认色板里的值
colors.get().bg           -- 当前变体的值（含 on_colors 的改动）
colors.util.contrast("#EDE6DA", "#0B0B0D")  -- 15.86
```

`colors.get()` 返回的就是主题实际在用的那张色板，所以能反映 `on_colors` 的改动。只读——
高亮已经生成过了，直接改它会把主题弄成两半；要改色请用 `on_colors`。

`loong.util` 还提供 `blend` / `lighten` / `darken` / `luminance`。

`:checkhealth loong` 会检查加载、当前变体、terminal 配色，并断言 default / blade / paper
三种变体的对比度。

## 终端 / 编辑器配套

`extras/` 提供从色板直接生成的配套配色（不手抄 hex），覆盖 default / blade / paper：

- `extras/windows-terminal/*.json` — Windows Terminal 配色方案
- `extras/wezterm/*.toml` — WezTerm 的 `[colors]`
- `extras/ghostty/*` — Ghostty 主题
- `extras/alacritty/*.yml` — Alacritty 配色
- `extras/tmux/*.conf` — tmux 状态栏 / pane 边框配色（`source-file` 引入）
- `extras/lazygit/*.yml` — lazygit 的 `gui.theme`
- `extras/delta/*.gitconfig` — delta diff 配色（`[delta]` 段）
- `extras/btop/*.theme` — btop 主题

改色板后重新生成：

```sh
nvim --headless --clean --cmd "set rtp+=." \
  -c "luafile scripts/gen-extras.lua" -c qa
```

## `:Loong` 命令

运行时调整，无需重启：

```
:Loong border meander|lattice|ice|gap|none  边框样式
:Loong winborder rounded|...            浮窗边框
:Loong frame_corner meander|square|round  pane 框四角
:Loong variant default|blade|paper      切换变体
:Loong accent shichen|cinnabar          点缀色来源（时辰 / 固定银朱）
:Loong transparent                      翻转透明背景
:Loong dim_inactive                     翻转非活动压暗
:Loong active_border                    翻转活动分隔线高亮
:Loong pane_frame                       翻转聚焦 pane 矩形框
:Loong pane_frame_mode flash|always|off 框亮多久
:Loong pane_frame_edges screen|shared    框是否贴屏幕边缘
:Loong italic_comments                  翻转斜体注释
:Loong bold_keywords                    翻转关键字加粗
:Loong terminal_colors                  翻转 terminal 16 色
:Loong reload                           重新加载主题
:Loong info                             查看当前配置
```

都支持 `<TAB>` 补全。`:Loong` 的修改是运行时的，想持久化请写进 `setup()`。

## lualine

主题文件已内置。loong 加载时会把默认的 `mode` 段自动换成印章式（朱底单字
`常/挿/視/擇/令/替`）——所以**零配置**印章就是开的，前提是你没显式配过
`lualine_a`：

```lua
-- 什么都不用写；`:colorscheme loong` 已自动开印章
```

`loong-paper` 有独立的 `loong-paper` 主题文件，`loong` 会自动跟随当前变体。

想要回经典的 `NORMAL`/`INSERT` 文字，自己传 `sections.lualine_a = { "mode" }`
（loong 就不会动它）。

如果你是自己配 lualine（不走内置主题），也可以用包装拿到默认印章：

```lua
require("loong.lualine").setup({ options = { theme = "loong" } })
-- 或 lazy.nvim 的 opts 函数里：
opts = function(_, opts)
  return require("loong.lualine").with_seal(opts)
end
```

## 许可

[MIT](./LICENSE) © pyman666
