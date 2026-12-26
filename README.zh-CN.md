# loong.nvim

[English](README.md) | **简体中文**

<div align="center">
  <img src="https://github.com/user-attachments/assets/9aab0196-776d-4005-ae45-28e74f3d70ae" alt="loong：玄龙" width="800" />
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

## 三种模式

loong 内部解耦为**配色（colorscheme）**与**中国风组件（components）**两层，通过 `mode` 提供三种使用方式：

| 模式 | 说明 |
|---|---|
| `"theme"`（默认） | 配色 + 组件完整整体；组件颜色与 loong 色板及十二时辰点缀色联动 |
| `"colorscheme"` | 纯配色，只上高亮与终端 16 色，不触碰 `fillchars`、`winborder`、pane 框、lualine 与启动页 |
| `"components"` | 纯组件，保留你当前的 colorscheme（如 `tokyonight`/`catppuccin`），`pane_frame` / `active_border` / 时辰等自动跟随你的配色 |

```lua
-- 只用配色
require("loong").setup({ mode = "colorscheme" })

-- 只用组件，搭配你自己的配色
require("loong").setup({ mode = "components" })
```

## 中国风元素

除了配色，loong 在 `"theme"` / `"components"` 模式下默认提供几处中国风组件，每项都带独立开关：
启动页的玄龙 logo（`logo`）、印章式模式段（`seal`）、状态栏的中国时辰（`clock`）、
split 之间的盒线分隔（`border`），以及聚焦 pane 外面那圈框（`pane_frame`）。

### 玄龙 logo

loong 内置玄龙 ASCII 作为**默认** logo。加载时会自动把它设为 snacks.dashboard
的 `header`（已装 snacks 且你没显式设 header 时）——所以零配置就显示龙：

```lua
-- 什么都不用写；loong 自动把龙设为 snacks dashboard header
```

想关闭请设 `logo = false`，运行时切换：`:Loong logo`（默认按是否包含 `█`
方块字识别 LazyVim 启动页；如果你的自定义 header 也含 `█`，请设 `logo = false`）。

`require("loong.logo")` 留给手动用（自定义 dashboard、alpha 等）：

```lua
require("loong.logo").header()   -- 纯多行字符串
require("loong.logo").snacks()   -- snacks.dashboard header
```

header 颜色由主题的 `SnacksDashboardHeader`（银朱红，loong 的点睛红）负责。龙的样子见最上面的主图。

### 印章

状态栏左侧的模式段是一方印章：一个字压在色块上，色块跟着模式变。零配置默认开。

<div align="center">
  <img src="https://github.com/user-attachments/assets/6dd6af29-7904-4910-91db-e2237efa17f0" alt="loong 模式印章：挿 常 令 視 擇" width="700" />
</div>

| 印章 | Vim 模式 | 读音 | 取这个字的原因 |
|---|---|---|---|
| 常 | Normal | cháng | 平常——只是在移动 |
| 挿 | Insert | chā | 插入（「插」的异体） |
| 視 | Visual | shì | 看——正在选中 |
| 令 | Command-line | lìng | 下令 |
| 替 | Replace | tì | 替换 |
| 擇 | Terminal | zé | 择取——终端任务接管了这个 Buffer |

想保留 `NORMAL` / `INSERT` 纯文字，设 `seal = false`（LazyVim 默认的
`sections.lualine_a` 也是 `{ "mode" }`，只看它分不出「默认」和「想关」）。
运行时切换：`:Loong seal`。

### 中国时辰

<div align="center">
  <img src="https://github.com/user-attachments/assets/a7e4b3a4-76b7-471f-b697-2b9479f3ea56" alt="loong 十二时辰" width="700" />
</div>

状态栏最右侧默认显示当前时辰（两小时一档，如「申時」），固定按中国时区
（UTC+8）计算，与系统时区无关。**零配置就开**：loong 加载时会把 LazyVim 默认的
时钟（图标 + `HH:MM`）换成时辰，没有时间段的 lualine 则补一个。想关掉设
`clock = false`（或 `:Loong clock`）；你自己配过 `sections.lualine_z` 就尊重你的配置
（若自写时间函数输出形状与 LazyVim 默认时钟一致，即短前缀 + `HH:MM`，也请设
`clock = false` 保留）。
在 `"components"` 模式下，时辰不强写 loong 配色，自动跟随你当前的 lualine 主题。

| 时辰 | 现代时间（UTC+8） | 点缀色 | |
|---|---|---|---|
| 子 zǐ | 23:00–00:59 | 深蓝 `#177CB0` | ![](https://placehold.co/20x20/177CB0/177CB0.png) |
| 丑 chǒu | 01:00–02:59 | 紫 `#B06A80` | ![](https://placehold.co/20x20/B06A80/B06A80.png) |
| 寅 yín | 03:00–04:59 | 碧青 `#12A182` | ![](https://placehold.co/20x20/12A182/12A182.png) |
| 卯 mǎo | 05:00–06:59 | 朱橙 `#FF4C00` | ![](https://placehold.co/20x20/FF4C00/FF4C00.png) |
| 辰 chén | 07:00–08:59 | 柳绿 `#BCE672` | ![](https://placehold.co/20x20/BCE672/BCE672.png) |
| 巳 sì | 09:00–10:59 | 湖蓝 `#1685A9` | ![](https://placehold.co/20x20/1685A9/1685A9.png) |
| 午 wǔ | 11:00–12:59 | 银朱 `#F43E06`（默认） | ![](https://placehold.co/20x20/F43E06/F43E06.png) |
| 未 wèi | 13:00–14:59 | 明黄 `#F0C239` | ![](https://placehold.co/20x20/F0C239/F0C239.png) |
| 申 shēn | 15:00–16:59 | 竹青 `#789262` | ![](https://placehold.co/20x20/789262/789262.png) |
| 酉 yǒu | 17:00–18:59 | 群青 `#4C8DAE` | ![](https://placehold.co/20x20/4C8DAE/4C8DAE.png) |
| 戌 xū | 19:00–20:59 | 胭脂 `#B36D61` | ![](https://placehold.co/20x20/B36D61/B36D61.png) |
| 亥 hài | 21:00–22:59 | 月色 `#EACD76` | ![](https://placehold.co/20x20/EACD76/EACD76.png) |

想精确到「初/正」（各一小时）：

```lua
opts = function(_, opts)
  opts.sections.lualine_z = { require("loong.lualine").clock({ half = true }) }
  return opts
end
```

`offset` 覆盖时区偏移（默认 `8`），可在 `setup({ offset = ... })` 里统一配置，时辰显示与时辰点缀色共用同一个偏移。只要字符串：
`require("loong.clock").shichen_str()`。时辰两小时才变一次，不需要额外定时器。

### 时辰点缀

点睛色（光标 + 聚焦 pane 的框）就是上表的「点缀色」那一列，跟着当前时辰换。
**零配置默认开**（`accent = "shichen"`）。

只换点睛色，结构边框、diagnostics、语法色都不动。颜色在加载时按中国时区（UTC+8）
取当前时辰，切回 Neovim 或空闲时自动检查，跨档才换（无定时器）；`:Loong reload`
也会重取。想固定银朱：`accent = "cinnabar"` 或 `:Loong accent cinnabar`。

### 边界线

split 之间的分隔是盒线画出来的：默认一格双线回纹，另外还有三种观感。

<div align="center">
  <img src="https://github.com/user-attachments/assets/52a580a3-5726-4316-81f3-7d53add15a25" alt="loong 边框样式：冰裂纹、双线回纹、粗直线" width="700" />
</div>

| 值 | 效果 |
|---|---|
| `"meander"`（默认） | `║ ═ ╠ ╣ ╩ ╦ ╬` 双线回纹盒线，split 拐角相连 |
| `"lattice"` | `┃ ━ ┫ ┣ ┻ ┳ ╋` 单线盒线，split 拐角相连 |
| `"ice"` | `┊ ┄` 断续线，像冰面裂纹；Box Drawing 没有虚线拐角，交汇处只能退成 `┼` |
| `"gap"` | `█ ▄` 实心条：竖边整块、横边半块（字符格是 1:2，不这样横条会粗一倍），像一条暗红留白 |
| `"none"` | 不覆盖 `fillchars`（切回时还原主题改过的分隔字符），分隔线仍使用主题色 |

Neovim 的 split 之间固定只有 1 格，原生做不出真正多格 gap；屏幕最外沿也没有外框。

### 边框

`pane_frame = true`（默认）沿**聚焦 pane** 画完整一圈框，当「我在哪」的提示。
`frame_corner` 选四角：

<div align="center">
  <img src="https://github.com/user-attachments/assets/1a90e144-bd4c-4f5a-9261-628f8800407b" alt="loong 三种 pane 角：圆角、直角、回纹" width="700" />
</div>

`"meander"`（默认，`╔╗╚╝` 回纹角）、`"square"`（`┌┐└┘` 方角）、`"round"`（`╭╮╰╯` 圆角）。
`pane_frame_mode` 选亮多久：`"flash"`（默认）在焦点换过去时亮约两秒然后自动收掉；
`"always"` 一直开着；`"off"` 等同 `pane_frame = false`。默认的 flash 不占行、不动布局，
收掉后什么都不挡。默认 `pane_frame_edges = "screen"` 贴屏幕边也画，保证框完整可见；
改成 `"shared"` 则只画真实窗间分隔线（更克制但框可能不完整）。always 模式下顶边用
`winbar` 占一行，内容往下滚一行、不被压住（若窗口已有你自己的 `winbar`，顶边会
自动下移一行避开，不遮住原 `winbar`）；底边没有空行可用（Neovim 没有 winfooter，
窗口高度又必须铺满屏幕），收进 pane 自己的最后一行。浮窗不算 pane，单窗口或只有浮窗
时不画。

只想用矩形框、不要盒线的话：`border = "none"` + `pane_frame = true`。
`:Loong pane_frame` 可运行时开关。

## 色板

| 角色 | 中文名 | HEX | |
|---|---|---|---|
| 主背景 | 墨 | `#0B0B0D` | ![](https://placehold.co/20x20/0B0B0D/0B0B0D.png) |
| 结构边框 | 暗胭脂 | `#5E272C` | ![](https://placehold.co/20x20/5E272C/5E272C.png) |
| 点睛（光标/活动框） | 银朱（默认） | `#F43E06` | ![](https://placehold.co/20x20/F43E06/F43E06.png) |
| 错误 | 夕阳红 | `#F0432A` | ![](https://placehold.co/20x20/F0432A/F0432A.png) |
| 关键字 | 绛紫 | `#B06A80` | ![](https://placehold.co/20x20/B06A80/B06A80.png) |
| 数字/警告 | 琥珀黄 | `#FEBA07` | ![](https://placehold.co/20x20/FEBA07/FEBA07.png) |
| 函数/标题 | 缃色 | `#F0C239` | ![](https://placehold.co/20x20/F0C239/F0C239.png) |
| 类型 | 群青 | `#4C8DAE` | ![](https://placehold.co/20x20/4C8DAE/4C8DAE.png) |
| 字符串 | 竹青 | `#789262` | ![](https://placehold.co/20x20/789262/789262.png) |
| 注释 | 苍 | `#75878A` | ![](https://placehold.co/20x20/75878A/75878A.png) |
| 正文 | 缟 | `#EDE6DA` | ![](https://placehold.co/20x20/EDE6DA/EDE6DA.png) |

点睛色会随当前时辰变化，见[中国时辰](#中国时辰)。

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

`setup()` 在 `"theme"` / `"colorscheme"` 模式下会自动应用配色，不用再写
`vim.cmd.colorscheme("loong")`（`"components"` 模式下保留你当前的配色）。
要加载某个变体，在 `setup` 里传，或用 `:colorscheme loong-blade` / `loong-paper`。

LazyVim：把上面的 spec 放进 `lua/plugins/`，并在 `lua/config/lazy.lua` 里把
`opts = { colorscheme = "loong" }` 指过来即可。

## 配置

```lua
require("loong").setup({
  mode = "theme",             -- "theme"（默认，整体）| "colorscheme"（纯配色）| "components"（纯组件）
  transparent = false,        -- true: Normal bg = NONE
  border = "meander",         -- "meander" | "lattice" | "ice" | "gap" | "none"
  winborder = "rounded",      -- 浮窗边框：none/single/double/rounded/solid/shadow，或 false 不修改
  italic_comments = true,
  bold_keywords = false,
  styles = {                  -- 分组样式表，优先级高于上面两个旧开关
    comments  = { italic = true },
    keywords  = {},
    functions = {},
    variables = {},
  },
  seal = true,                -- 印章式 mode 段；false 回经典 NORMAL/INSERT
  clock = true,               -- 状态栏中国时辰段
  logo = true,                -- snacks.dashboard 玄龙默认 header
  offset = 8,                 -- 时辰与时辰点缀色共用的时区偏移（小时，默认 UTC+8）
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

`colors.get()` 返回 loong 当前（或已配置）变体色板的只读副本，包含 `on_colors` 的改动与当前时辰点缀色；想判断 loong 配色本身是否处于激活状态，请用 `require("loong").active_palette()`（在 `"components"` 模式或切换其他配色后返回 `nil`）。要改色请用 `on_colors`。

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
:Loong mode theme|colorscheme|components 切换模式（整体 / 纯配色 / 纯组件）
:Loong border meander|lattice|ice|gap|none  边框样式
:Loong winborder rounded|...|false     浮窗边框（false 表示不修改）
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
:Loong seal                             翻转印章式 mode 段
:Loong clock                            翻转状态栏中国时辰段
:Loong logo                             翻转启动页盘龙 logo
:Loong terminal_colors                  翻转 terminal 16 色
:Loong reload                           重新加载当前模式
:Loong info                             查看当前配置
```

都支持 `<TAB>` 补全。`:Loong` 的修改是运行时的，想持久化请写进 `setup()`。

## lualine

主题文件已内置。loong 加载时会把默认的 `mode` 段自动换成印章式（朱底单字
`常/挿/視/擇/令/替`）——所以**零配置**印章就是开的：`lualine_a` 还是默认的
`{ "mode" }` 就换，自己配过的段不动（想关掉设 `seal = false`）：

```lua
-- 什么都不用写；`:colorscheme loong` 已自动开印章
```

`loong-paper` 有独立的 `loong-paper` 主题文件，`loong` 会自动跟随当前变体。

想要回经典的 `NORMAL`/`INSERT` 文字，设 `seal = false`；LazyVim 默认的
`sections.lualine_a` 也是 `{ "mode" }`，光看它分不出「默认」和「想关」。
运行时切换：`:Loong seal`。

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
