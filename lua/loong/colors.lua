-- loong.nvim 公开色板：`require("loong.colors")`。
-- 既可以取当前变体的色板副本（`colors.get().red`），也能取默认色板（`colors.red`）。
-- 返回的均为独立拷贝，避免误改内部状态；要改色请用 `on_colors` 钩子。
local base = require("loong.palette")

local M = { util = require("loong.util") }

--- 当前显示变体的完整色板副本（含 terminal、on_colors 改动与时辰点缀色）。
--- 返回独立拷贝，修改返回表不会影响正在使用的主题色板。
---@return table
function M.get()
  return vim.deepcopy(require("loong.colorscheme").palette_for())
end

--- 默认（dark）色板副本，不随变体变化。
---@return table
function M.default()
  return vim.deepcopy(base)
end

-- `colors.red` / `colors.bg` 等直接取默认色板，禁止通过模块表原地改色。
return setmetatable(M, {
  __index = function(_, key)
    local v = base[key]
    return type(v) == "table" and vim.deepcopy(v) or v
  end,
  __newindex = function(_, key)
    error(("loong.colors 是只读接口，不能直接修改 %q（请使用 setup({ on_colors = ... })）"):format(tostring(key)), 2)
  end,
})
