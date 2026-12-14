-- loong.nvim 公开色板：`require("loong.colors")`。
-- 既可以直接取当前变体的色（`colors.get().red`），也能取默认色板（`colors.red`）。
local base = require("loong.palette")

local M = { util = require("loong.util") }

--- 当前显示变体的完整色板（含 terminal、时辰点缀色）。`default`/`blade`/`paper` 都适用。
---@return table
function M.get()
  local loong = require("loong")
  local cfg = require("loong.config")
  local name = (loong.active and loong.active()) or cfg.get().variant
  local palette = require("loong.variants").resolve(name)
  -- 时辰点缀由 load() 在 on_colors 之后应用；这里按同样的规则补齐，保证查询一致。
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
