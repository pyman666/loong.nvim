-- loong.nvim 公开色板：`require("loong.colors")`。
-- 既可以直接取当前变体的色（`colors.get().red`），也能取默认色板（`colors.red`）。
local base = require("loong.palette")

local M = { util = require("loong.util") }

--- 当前显示变体的完整色板（含 terminal、时辰点缀色）。`default`/`blade`/`paper` 都适用。
--- 加载过主题时返回的就是 highlights 实际使用的那张表（含 `on_colors` 的改动）；
--- 返回的是主题自己的色板，只读——要改色请用 `on_colors`，不要原地改。
---@return table
function M.get()
  local loong = require("loong")
  -- 已加载：直接用 load() 真正应用的那张。重算的话拿不到 on_colors 改过的值，
  -- 而且每次查询都要深拷贝整个色板（lualine 组件每次重绘都会问一次）。
  local active = loong.active_palette and loong.active_palette()
  if active then
    return active
  end
  -- 还没 load()（例如在 colorscheme 之前查询）：按 load() 的规则现场算一份。
  local cfg = require("loong.config")
  local name = (loong.active and loong.active()) or cfg.get().variant
  local palette = require("loong.variants").resolve(name)
  require("loong.variants").apply_accent(
    palette,
    cfg.get().accent,
    require("loong.clock").index(),
    palette.border_active
  )
  return palette
end

--- 默认（dark）色板，不随变体变化。
---@return table
function M.default()
  return base
end

-- `colors.red` / `colors.bg` 等直接取默认色板，保持旧用法可用。
return setmetatable(M, { __index = base })
