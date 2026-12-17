# loong.nvim

**English** | [简体中文](README.zh-CN.md)

<div align="center">
  <img src="https://pbs.twimg.com/media/HZewQZGbwAAH-x_?format=png&name=large" alt="loong screenshot 1" width="800" />
  <br /><br />
  <img src="https://pbs.twimg.com/media/HZewRWTbAAAf9Oh?format=jpg&name=large" alt="loong screenshot 2" width="800" />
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

## Palette

| Role | Name | HEX |
|---|---|---|
| Background | 墨 (ink) | `#0B0B0D` |
| Structural border | 暗胭脂 (muted rouge) | `#5E272C` |
| Accent (cursor / active frame) | 银朱 (vermilion, default) | `#F43E06` |
| Error | 夕阳红 (sunset red) | `#F0432A` |
| Keyword | 绛紫 (dark purple) | `#B06A80` |
| Number / warning | 琥珀黄 (amber) | `#FEBA07` |
| Function / title | 缃色 (light gold) | `#F0C239` |
| Type | 群青 (ultramarine) | `#4C8DAE` |
| String | 竹青 (bamboo green) | `#789262` |
| Comment | 苍 (pale grey) | `#75878A` |
| Body text | 缟 (warm white) | `#EDE6DA` |

The accent follows the current Chinese hour (时辰) — see [Accent by 时辰](#accent-by-时辰).

## Chinese-style elements

Beyond the palette, loong ships several Chinese details by default: the coiled-dragon
logo on the dashboard, the Chinese hour (时辰) in the statusline, and an accent that
follows the Chinese hour.

### Coiled-dragon logo

loong ships its coiled-dragon (盘龙) ASCII as the **default** logo. When loong
loads it auto-sets it as the snacks.dashboard `header` (only if snacks is present
and you haven't set a header yourself) — so with zero config the dragon shows:

```lua
-- nothing to do; loong sets the dragon as the snacks dashboard header
```

`require("loong.logo")` is there for manual use (custom dashboards, alpha, ...):

```lua
require("loong.logo").header()   -- plain multi-line string
require("loong.logo").snacks()   -- snacks.dashboard header
```

The header colour is the theme's `SnacksDashboardHeader` (cinnabar red, the loong
signature red).

### Chinese hour

The far right of the statusline shows the current 时辰 — a two-hour traditional
Chinese time block such as `申時`, always in China time (UTC+8) regardless of your
system timezone. **On by default, zero config**: when loong loads it swaps
LazyVim's default clock (icon + `HH:MM`) for the 时辰, or adds one when lualine has no time
segment. If you set `sections.lualine_z` yourself, yours is respected (set it to
something else or `{}` to drop the clock).

For the finer `申初` / `申正` form (one hour each):

```lua
opts = function(_, opts)
  opts.sections.lualine_z = { require("loong.lualine").clock({ half = true }) }
  return opts
end
```

`offset` overrides the hour offset (default `8`). Plain string:
`require("loong.clock").shichen_str()`. A 时辰 only changes every two hours, so no
extra timer is needed.

### Accent by 时辰

The accent — the cursor and the focused pane's frame — follows the current Chinese
hour (时辰, UTC+8). **On by default, zero config** (`accent = "shichen"`). Each of the
twelve 时辰 has its own colour:

| 时辰 | Accent | 时辰 | Accent |
| :--- | :----- | :--- | :----- |
| 子   | Deep blue        | 午 | Cinnabar |
| 丑   | Purple           | 未 | Bright gold |
| 寅   | Teal             | 申 | Bamboo green |
| 卯   | Vermilion orange | 酉 | Azure |
| 辰   | Willow green     | 戌 | Rose |
| 巳   | Lake blue        | 亥 | Moonlight |

Only the accent moves: structural borders, diagnostics and syntax colours stay put.
The colour is checked when loong loads, and again when you return to Neovim or go
idle, so it follows the current 时辰 without a timer. `:Loong reload` also refreshes
it. Pin the classic cinnabar with `accent = "cinnabar"` or `:Loong accent cinnabar`.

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
    require("loong").setup({}) -- 自动把配色应用成 loong，不用再 vim.cmd.colorscheme
  end,
}
```

`setup()` applies the colorscheme itself, so no `vim.cmd.colorscheme("loong")` is
needed. To load a specific variant, pass it to `setup` or use
`:colorscheme loong-blade` / `loong-paper`.

LazyVim: drop the spec above into `lua/plugins/` and point
`opts = { colorscheme = "loong" }` in `lua/config/lazy.lua` at it.

## Configuration

```lua
require("loong").setup({
  transparent = false,        -- true: Normal bg = NONE
  border = "meander",         -- "meander" | "lattice" | "ice" | "gap" | "none"
  winborder = "rounded",      -- float border: none/single/double/rounded/solid/shadow
  italic_comments = true,
  bold_keywords = false,
  styles = {                  -- per-group styling (overrides the two flags above)
    comments  = { italic = true },
    keywords  = {},
    functions = {},
    variables = {},
  },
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

### Pane borders: separators vs. frames

Two looks, usable together:

- **`border = "meander"`** (default, native): double-line box drawing (`║ ═ ╬`) between
  splits — a **separator** between two windows. `"lattice"` uses single-line box drawing
  (`┃ ━ ╋`); `"ice"` switches to dashed lines (`┊ ┄`) for a cracked-ice look. A Neovim
  split is always exactly one cell, so it cannot form a complete rectangle.
- **`pane_frame = true`** (default): borrows from colorful-winsep.nvim, using
  `nvim_open_win` to draw a frame around the **focused pane** (vermilion).
  `frame_corner` picks the shape: `"meander"` (default, `╔╗╚╝`), `"square"` (`┌┐└┘`)
  or `"round"` (`╭╮╰╯`). `pane_frame_mode` picks how long it stays: `"flash"` (default)
  lights it up for about two seconds when focus moves and then removes it; `"always"`
  keeps it on; `"off"` is the same as `pane_frame = false`. The frame is only a
  "where am I" marker, so the default flash never touches the layout and nothing stays
  hidden. With the default `pane_frame_edges = "screen"`, the frame is drawn at screen
  edges too, so it is always complete (that side lands on the outermost gutter/content);
  `"shared"` draws only real window seams and skips screen edges (more restrained, but the
  frame may be incomplete). In `"always"` mode the top edge reserves a `winbar` row, so
  the content scrolls down one line instead of being covered; the bottom edge has no free
  row (Neovim has no winfooter and window heights must fill the screen), so it moves
  inside the pane's own last row, covering that row's content. Floating windows do not
  count as panes: no frame with a single window or only floats.

If you want the frame without box lines: `border = "none"` + `pane_frame = true`.
Toggle at runtime with `:Loong pane_frame`, switch how long it stays with
`:Loong pane_frame_mode flash|always|off`.

### Border styles

| Value | Effect |
|---|---|
| `"meander"` (default) | Double-line box drawing `║ ═ ╠ ╣ ╩ ╦ ╬`; split corners join up |
| `"lattice"` | Single-line box drawing `┃ ━ ┫ ┣ ┻ ┳ ╋`; split corners join up |
| `"ice"` | Dashed box drawing `┊ ┄` — reads as cracks in ice rather than a wooden lattice. Box Drawing has no dashed junctions, so crossings fall back to `┼` |
| `"gap"` | Solid bar `█ ▄`: full block for vertical, half block for horizontal, so both read equally thick — a dark-red gutter |
| `"none"` | Leaves `fillchars` untouched (restores the separator glyphs the theme changed when switching back); separators still use theme colors |

> A Neovim split is fixed at one cell, so a true multi-cell gap is not natively possible;
> there is no outer frame at the screen edge either.
> v1 starts with "one-cell red box lines + inner gutter"; see `:help loong` for details.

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

`colors.get()` returns the palette the theme is actually using, so it reflects `on_colors` changes. Read it;
don't mutate it (highlights are already generated) — use `on_colors` to change colours.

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
:Loong border meander|lattice|ice|gap|none  border style
:Loong winborder rounded|...            float border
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
:Loong terminal_colors                  toggle terminal 16 colors
:Loong reload                           reload the colorscheme
:Loong info                             show current configuration
```

All commands support `<TAB>` completion. `:Loong` changes are runtime-only; write them
into `setup()` to persist.

## lualine

The theme file is bundled. When loong loads it auto-swaps the default `mode`
segment for the seal-style block (a cinnabar square with a single character
`常/挿/視/擇/令/替`) — so with **zero config** the seal is on, as long as you
haven't set a custom `lualine_a`:

```lua
-- nothing to do; `:colorscheme loong` already enables the seal
```

`loong-paper` gets its own `loong-paper` theme file and `loong` follows the active
variant automatically.

To keep the classic `NORMAL`/`INSERT` text instead of the seal, set
`sections.lualine_a = { "mode" }` yourself (loong then leaves it alone).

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
