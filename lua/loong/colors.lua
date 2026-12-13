-- loong.nvim 公开色板：`require("loong.colors")`。
-- 既可以直接取当前变体的色（`colors.get().red`），也能取默认色板（`colors.red`）。
local base = require("loong.palette")

local M = { util = require("loong.util") }

--- 当前显示变体的完整色板（含 terminal）。`default`/`blade`/`paper` 都适用。
---@return table
function M.get()
  local loong = require("loong")
  local cfg = require("loong.config")
  local name = (loong.active and loong.active()) or cfg.get().variant
  return (require("loong.variants").resolve(name))
end

--- 默认（dark）色板，不随变体变化。
---@return table
function M.default()
  return base
end

-- `colors.red` / `colors.bg` 等直接取默认色板，保持旧用法可用。
return setmetatable(M, { __index = base })
