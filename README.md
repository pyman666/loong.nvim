# loong.nvim

**English** | [简体中文](README.zh-CN.md)

<div align="center">
  <img src="https://github.com/user-attachments/assets/9aab0196-776d-4005-ae45-28e74f3d70ae" alt="loong: the coiled dragon" width="800" />
</div>

<div align="center">
  <img src="https://img.shields.io/badge/Neovim-0.12%2B-57A143?logo=neovim&logoColor=white" alt="Neovim" />
  <img src="https://img.shields.io/badge/Lua-%E2%9C%93-2C2D72?logo=lua&logoColor=white" alt="Lua" />
  <img src="https://img.shields.io/badge/Windows-%E2%9C%93-0078D4?logo=windows&logoColor=white" alt="Windows" />
  <img src="https://img.shields.io/badge/macOS-%E2%9C%93-000000?logo=apple&logoColor=white" alt="macOS" />
  <img src="https://img.shields.io/badge/Linux-%E2%9C%93-FCC624?logo=linux&logoColor=black" alt="Linux" />
  <img src="https://img.shields.io/badge/License-MIT-B91C1C?logo=opensourceinitiative&logoColor=white" alt="License: MIT" />
</div>

A Neovim colorscheme with a black background and classical Chinese reds. **Red is an accent, not the base**: body text is warm white (缟, gǎo), the accent (cinnabar 银朱 by default) lights only the cursor and the focused pane frame, structural borders recede quietly in muted rouge (暗胭脂), keywords use dark purple (绛紫), and cyan, blue and gold each carry their own semantics — plenty of breathing room, with the accent lighting up only where you focus.

## Modes

loong is split into two decoupled layers — the **colorscheme** (palette, highlights, terminal colors, variants) and the **UI components** (mode seal, Chinese hour, coiled-dragon logo, split borders, focused-pane frame) — selectable via `mode`:

| Mode | What it enables |
|---|---|
| `"theme"` (default) | Colorscheme + UI components as a cohesive whole; components follow loong's palette and 时辰 accent |
| `"colorscheme"` | Palette and highlights only — leaves `fillchars`, `winborder`, pane frame, lualine and dashboard untouched |
| `"components"` | UI components only — keeps your current colorscheme (`tokyonight`, `catppuccin`, etc.) and adapts `pane_frame` / `active_border` / `clock` colors to it |

```lua
-- Pure colorscheme
require("loong").setup({ mode = "colorscheme" })

-- Components only on top of another colorscheme
require("loong").setup({ mode = "components" })
```

## Chinese-style elements

Beyond the palette, loong ships several Chinese details by default (in `"theme"` and `"components"` modes), each with its own toggle:
the coiled-dragon (玄龙) logo (`logo`), the seal-style mode segment (`seal`), the Chinese
hour (`clock`), the box-drawn separators (`border`), and the focused-pane frame (`pane_frame`).

### Coiled-dragon logo

loong ships its coiled-dragon (玄龙) ASCII as the **default** logo. When loong
loads it auto-sets it as the snacks.dashboard `header` (only if snacks is present
and you haven't set a header yourself) — so with zero config the dragon shows:

```lua
-- nothing to do; loong sets the dragon as the snacks dashboard header
```

Set `logo = false` to disable it, or toggle at runtime with `:Loong logo` (loong
recognises LazyVim's default block-character header by `█`; if your custom header
also uses `█`, set `logo = false`).

`require("loong.logo")` is there for manual use (custom dashboards, alpha, ...):

```lua
require("loong.logo").header()   -- plain multi-line string
require("loong.logo").snacks()   -- snacks.dashboard header
```

The header colour is the theme's `SnacksDashboardHeader` (cinnabar red, the loong
signature red). The dragon itself is the image at the top of this page.

### Mode seal

The statusline's mode segment is a seal: one character on a coloured square, and the
square takes the mode's colour. On by default, zero config.

<div align="center">
  <img src="https://github.com/user-attachments/assets/6dd6af29-7904-4910-91db-e2237efa17f0" alt="loong mode seal: 挿 常 令 視 擇" width="700" />
</div>

| Seal | Vim mode | Character | Why this character |
|---|---|---|---|
| 常 | Normal | 常 (cháng) | ordinary — you are just moving around |
| 挿 | Insert | 挿 (chā) | to insert (variant of 插) |
| 視 | Visual | 視 (shì) | to look at — you are selecting |
| 令 | Command-line | 令 (lìng) | an order |
| 替 | Replace | 替 (tì) | to replace |
| 擇 | Terminal | 擇 (zé) | to choose — the terminal job owns the buffer |

To keep the classic `NORMAL`/`INSERT` text instead of the seal, set `seal = false`
(LazyVim's default `sections.lualine_a` is also `{ "mode" }`, so that alone cannot tell
"default" from "opt out"). `:Loong seal` toggles it at runtime.

### Chinese hour

<div align="center">
  <img src="https://github.com/user-attachments/assets/a7e4b3a4-76b7-471f-b697-2b9479f3ea56" alt="loong 时辰: the twelve two-hour blocks" width="700" />
</div>

The far right of the statusline shows the current 时辰 — a two-hour traditional
Chinese time block such as `申時`, always in China time (UTC+8) regardless of your
system timezone. **On by default, zero config**: when loong loads it swaps
LazyVim's default clock (icon + `HH:MM`) for the 时辰, or adds one when lualine has no time
segment. Set `clock = false` (or `:Loong clock`) to disable it; if you set
`sections.lualine_z` yourself, yours is respected (functions returning a short
prefix + `HH:MM` are treated as LazyVim's default clock — set `clock = false` to
keep a custom `HH:MM` clock). In `"components"` mode the clock
inherits your active lualine theme colors instead of forcing loong's accent.

| 时辰 | Modern hours (UTC+8) | Accent | |
|---|---|---|---|
| 子 (zǐ) | 23:00–00:59 | deep blue `#177CB0` | ![](https://placehold.co/20x20/177CB0/177CB0.png) |
| 丑 (chǒu) | 01:00–02:59 | purple `#B06A80` | ![](https://placehold.co/20x20/B06A80/B06A80.png) |
| 寅 (yín) | 03:00–04:59 | teal `#12A182` | ![](https://placehold.co/20x20/12A182/12A182.png) |
| 卯 (mǎo) | 05:00–06:59 | vermilion orange `#FF4C00` | ![](https://placehold.co/20x20/FF4C00/FF4C00.png) |
| 辰 (chén) | 07:00–08:59 | willow green `#BCE672` | ![](https://placehold.co/20x20/BCE672/BCE672.png) |
| 巳 (sì) | 09:00–10:59 | lake blue `#1685A9` | ![](https://placehold.co/20x20/1685A9/1685A9.png) |
| 午 (wǔ) | 11:00–12:59 | cinnabar `#F43E06` (default) | ![](https://placehold.co/20x20/F43E06/F43E06.png) |
| 未 (wèi) | 13:00–14:59 | bright gold `#F0C239` | ![](https://placehold.co/20x20/F0C239/F0C239.png) |
| 申 (shēn) | 15:00–16:59 | bamboo green `#789262` | ![](https://placehold.co/20x20/789262/789262.png) |
| 酉 (yǒu) | 17:00–18:59 | azure `#4C8DAE` | ![](https://placehold.co/20x20/4C8DAE/4C8DAE.png) |
| 戌 (xū) | 19:00–20:59 | rose `#B36D61` | ![](https://placehold.co/20x20/B36D61/B36D61.png) |
| 亥 (hài) | 21:00–22:59 | moonlight `#EACD76` | ![](https://placehold.co/20x20/EACD76/EACD76.png) |

For the finer `申初` / `申正` form (one hour each):

```lua
opts = function(_, opts)
  opts.sections.lualine_z = { require("loong.lualine").clock({ half = true }) }
  return opts
end
```

`offset` overrides the UTC hour offset (default `8`) for both the statusline clock and the 时辰 accent (can be set globally in `setup({ offset = ... })` or per-component). Plain string:
`require("loong.clock").shichen_str()`. A 时辰 only changes every two hours, so no
extra timer is needed.

### Accent by 时辰

The accent — the cursor and the focused pane's frame — is the Accent column above: it
follows the current Chinese hour (UTC+8). **On by default, zero config**
(`accent = "shichen"`).

Only the accent moves: structural borders, diagnostics and syntax colours stay put.
The colour is checked when loong loads, and again when you return to Neovim or go
idle, so it follows the current 时辰 without a timer. `:Loong reload` also refreshes
it. Pin the classic cinnabar with `accent = "cinnabar"` or `:Loong accent cinnabar`.

### Borders (边界线)

The separators between splits are box-drawn: one cell of double-line meander by default,
with three other looks.

<div align="center">
  <img src="https://github.com/user-attachments/assets/52a580a3-5726-4316-81f3-7d53add15a25" alt="loong border styles: ice, double line, bold solid" width="700" />
</div>

| Value | Effect |
|---|---|
| `"meander"` (default) | Double-line box drawing `║ ═ ╠ ╣ ╩ ╦ ╬`; split corners join up |
| `"lattice"` | Single-line box drawing `┃ ━ ┫ ┣ ┻ ┳ ╋`; split corners join up |
| `"ice"` | Dashed box drawing `┊ ┄` — reads as cracks in ice rather than a wooden lattice. Box Drawing has no dashed junctions, so crossings fall back to `┼` |
| `"gap"` | Solid bar `█ ▄`: full block for vertical, half block for horizontal, so both read equally thick — a dark-red gutter |
| `"none"` | Leaves `fillchars` untouched (restores the separator glyphs the theme changed when switching back); separators still use theme colors |

A Neovim split is fixed at one cell, so a true multi-cell gap is not natively possible,
and there is no outer frame at the screen edge.

### Pane frame (边框)

`pane_frame = true` (default) draws a complete frame around the **focused pane** — the
"where am I" marker. `frame_corner` picks the corners:

<div align="center">
  <img src="https://github.com/user-attachments/assets/1a90e144-bd4c-4f5a-9261-628f8800407b" alt="loong pane corners: rounded, square, double-line" width="700" />
</div>

`"meander"` (default, `╔╗╚╝`), `"square"` (`┌┐└┘`) or `"round"` (`╭╮╰╯`).
`pane_frame_mode` picks how long it stays: `"flash"` (default) lights it up for about two
seconds when focus moves and then removes it; `"always"` keeps it on; `"off"` is the same
as `pane_frame = false`. The default flash never touches the layout and nothing stays
hidden. With the default `pane_frame_edges = "screen"` the frame is drawn at screen edges
too, so it is always complete; `"shared"` draws only real window seams (more restrained,
but the frame may be incomplete). In `"always"` mode the top edge reserves a `winbar` row,
so the content scrolls down one line instead of being covered (if the window already
has your own `winbar`, the top edge shifts down one row so your `winbar` stays visible);
the bottom edge has no free
row (Neovim has no winfooter and window heights must fill the screen), so it moves inside
the pane's own last row. Floating windows do not count as panes: no frame with a single
window or only floats.

Want the frame without box lines? `border = "none"` + `pane_frame = true`.
Toggle at runtime with `:Loong pane_frame`, switch how long it stays with
`:Loong pane_frame_mode flash|always|off`.

## Palette

| Role | Name | HEX | |
|---|---|---|---|
| Background | 墨 (ink) | `#0B0B0D` | ![](https://placehold.co/20x20/0B0B0D/0B0B0D.png) |
| Structural border | 暗胭脂 (muted rouge) | `#5E272C` | ![](https://placehold.co/20x20/5E272C/5E272C.png) |
| Accent (cursor / active frame) | 银朱 (vermilion, default) | `#F43E06` | ![](https://placehold.co/20x20/F43E06/F43E06.png) |
| Error | 夕阳红 (sunset red) | `#F0432A` | ![](https://placehold.co/20x20/F0432A/F0432A.png) |
| Keyword | 绛紫 (dark purple) | `#B06A80` | ![](https://placehold.co/20x20/B06A80/B06A80.png) |
| Number / warning | 琥珀黄 (amber) | `#FEBA07` | ![](https://placehold.co/20x20/FEBA07/FEBA07.png) |
| Function / title | 缃色 (light gold) | `#F0C239` | ![](https://placehold.co/20x20/F0C239/F0C239.png) |
| Type | 群青 (ultramarine) | `#4C8DAE` | ![](https://placehold.co/20x20/4C8DAE/4C8DAE.png) |
| String | 竹青 (bamboo green) | `#789262` | ![](https://placehold.co/20x20/789262/789262.png) |
| Comment | 苍 (pale grey) | `#75878A` | ![](https://placehold.co/20x20/75878A/75878A.png) |
| Body text | 缟 (warm white) | `#EDE6DA` | ![](https://placehold.co/20x20/EDE6DA/EDE6DA.png) |

The accent follows the current Chinese hour — see [Chinese hour](#chinese-hour).

## Requirements

- Neovim **0.12+**
  (split box-drawing borders rely on `fillchars` corner support for
  `horiz / vertleft / vertright / verthoriz`; floating-window borders rely on `winborder`)
- Global statusline: `vim.o.laststatus = 3` (on by default in LazyVim). Only a global
  statusline lets horizontal separators be drawn as continuous box lines; otherwise you
  only get vertical lines.

## Installation

lazy.nvim:

```lua
{
  "pyman666/loong.nvim",
  priority = 1000,
  lazy = false,
  config = function()
    require("loong").setup({}) -- applies loong automatically; no vim.cmd.colorscheme needed
  end,
}
```

`setup()` applies the colorscheme itself in `"theme"` and `"colorscheme"` modes (in
`"components"` mode it leaves your active colorscheme untouched). To load a specific
variant, pass it to `setup` or use `:colorscheme loong-blade` / `loong-paper`.

LazyVim: drop the spec above into `lua/plugins/` and point
`opts = { colorscheme = "loong" }` in `lua/config/lazy.lua` at it.

## Configuration

```lua
require("loong").setup({
  mode = "theme",             -- "theme" (default) | "colorscheme" | "components"
  transparent = false,        -- true: Normal bg = NONE
  border = "meander",         -- "meander" | "lattice" | "ice" | "gap" | "none"
  winborder = "rounded",      -- float border: none/single/double/rounded/solid/shadow, or false to leave untouched
  italic_comments = true,
  bold_keywords = false,
  styles = {                  -- per-group styling (overrides the two flags above)
    comments  = { italic = true },
    keywords  = {},
    functions = {},
    variables = {},
  },
  seal = true,                -- seal-style mode segment; false = classic NORMAL/INSERT
  clock = true,               -- Chinese hour (时辰) in lualine_z
  logo = true,                -- coiled-dragon default header for snacks.dashboard
  offset = 8,                 -- UTC hour offset shared by clock and shichen accent
  terminal_colors = true,     -- populate terminal_color_0..15
  dim_inactive = true,        -- dim inactive window backgrounds
  active_border = false,      -- opt-in: tint the focused pane's separators with the accent
  pane_frame = true,          -- frame around the focused pane (native floats)
  pane_frame_mode = "flash",  -- "flash" (light up ~2s on focus, default) | "always" | "off"
  pane_frame_edges = "screen", -- "screen": draw at screen edges too (default, complete frame) | "shared": real window seams only
  frame_corner = "meander",   -- pane frame corners: "meander" (╔╗╚╝) | "square" (┌┐└┘) | "round" (╭╮╰╯)
  accent = "shichen",         -- accent source: shichen (follow Chinese hour, default) | cinnabar (fixed)
  variant = "default",        -- "default" | "blade" | "paper"
  on_colors = function(c) end, -- tweak the resolved palette before highlights are built
  on_highlights = function(hl, c) end, -- tweak/override highlight definitions
})
```

See `:help loong` for the full documentation.

## Variants

Besides `loong` (default) there is a high-contrast variant, `loong-blade`: blacker
background, brighter text and red, comments lifted to ≥ 4.5:1, inactive panes not
dimmed, keywords bold.

There is also a light variant, `loong-paper` (宣纸 / rice paper): warm paper background,
ink-black text, cinnabar accents darkened so every text colour stays ≥ 4.5:1 on paper.
Use it for daylight or projectors; `background` is switched to `light` automatically.

Changing `background` yourself also switches variants: `:set background=light` moves to
`loong-paper`, and `:set background=dark` returns to the dark variant you used last
(`loong` or `loong-blade`).

```lua
vim.cmd.colorscheme("loong")        -- default (dark)
vim.cmd.colorscheme("loong-blade")  -- high contrast (dark)
vim.cmd.colorscheme("loong-paper")  -- light (rice paper)
```

Things like `:Loong transparent` keep the variant you are currently viewing.

## Customization

The palette is exposed, and two hooks let you adjust it without forking:

```lua
require("loong").setup({
  on_colors = function(c)
    c.bg = "#0A0A0C"          -- edit the resolved palette (per variant)
  end,
  on_highlights = function(hl, c)
    hl.Comment = { fg = c.muted, italic = false }
    hl.MyPluginGroup = { fg = c.gold }
  end,
})
```

Read the active palette at runtime:

```lua
local colors = require("loong.colors")
colors.red                -- default palette value
colors.get().bg           -- active variant's value (includes on_colors edits)
colors.util.contrast("#EDE6DA", "#0B0B0D")  -- 15.86
```

`colors.get()` returns a read-only copy of loong's active (or configured) palette, including `on_colors` edits and the current 时辰 accent. Use `require("loong").active_palette()` to check whether loong's colorscheme is currently active (`nil` in `"components"` mode or under another colorscheme). To customize colours, use `on_colors`.

`loong.util` also provides `blend`, `lighten`, `darken`, `luminance`.

Run `:checkhealth loong` to verify the load, the active variant, terminal colours and
the text contrast ratios of all three variants.

## Terminal / editor extras

`extras/` ships matching colours generated straight from the palette (no hand-copied
hex), for the default, blade and paper variants:

- `extras/windows-terminal/*.json` — Windows Terminal colour schemes
- `extras/wezterm/*.toml` — WezTerm `[colors]` blocks
- `extras/ghostty/*` — Ghostty themes
- `extras/alacritty/*.yml` — Alacritty colour schemes
- `extras/tmux/*.conf` — tmux status bar / pane border colours (`source-file`)
- `extras/lazygit/*.yml` — lazygit `gui.theme`
- `extras/delta/*.gitconfig` — delta diff colours (`[delta]` section)
- `extras/btop/*.theme` — btop themes

Regenerate after changing the palette:

```sh
nvim --headless --clean --cmd "set rtp+=." \
  -c "luafile scripts/gen-extras.lua" -c qa
```

## The `:Loong` command

Runtime tweaks, no restart needed:

```
:Loong mode theme|colorscheme|components switch mode (full theme / colorscheme only / components only)
:Loong border meander|lattice|ice|gap|none  border style
:Loong winborder rounded|...|false     float border (false leaves untouched)
:Loong frame_corner meander|square|round  focused-pane frame corners
:Loong variant default|blade|paper      switch variant
:Loong accent shichen|cinnabar          accent source (Chinese hour / fixed cinnabar)
:Loong transparent                      toggle transparent background
:Loong dim_inactive                     toggle dimming of inactive windows
:Loong active_border                    toggle active separator highlight
:Loong pane_frame                       toggle the focused-pane frame
:Loong pane_frame_mode flash|always|off  how long the frame stays
:Loong pane_frame_edges screen|shared   draw the frame at screen edges?
:Loong italic_comments                  toggle italic comments
:Loong bold_keywords                    toggle bold keywords
:Loong seal                             toggle the seal-style mode segment
:Loong clock                            toggle the Chinese hour segment
:Loong logo                             toggle the coiled-dragon dashboard header
:Loong terminal_colors                  toggle terminal 16 colors
:Loong reload                           reload current mode
:Loong info                             show current configuration
```

All commands support `<TAB>` completion. `:Loong` changes are runtime-only; write them
into `setup()` to persist.

## lualine

The theme file is bundled. When loong loads it auto-swaps the default `mode`
segment for the seal-style block (a cinnabar square with a single character
`常/挿/視/擇/令/替`) — so with **zero config** the seal is on: a `lualine_a` that is
still the default `{ "mode" }` gets replaced, a custom one is left alone:

```lua
-- nothing to do; `:colorscheme loong` already enables the seal
```

`loong-paper` gets its own `loong-paper` theme file and `loong` follows the active
variant automatically.

To keep the classic `NORMAL`/`INSERT` text instead of the seal, set `seal = false`
(LazyVim's default `sections.lualine_a` is also `{ "mode" }`, so that alone cannot tell
"default" from "opt out"). `:Loong seal` toggles it at runtime.

If you configure lualine yourself (not via the bundled theme), you can still use
the wrapper to get the seal by default:

```lua
require("loong.lualine").setup({ options = { theme = "loong" } })
-- or, inside a lazy.nvim `opts` function:
opts = function(_, opts)
  return require("loong.lualine").with_seal(opts)
end
```

## License

[MIT](./LICENSE) © pyman666
