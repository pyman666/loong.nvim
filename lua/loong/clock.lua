-- loong.nvim 中国时辰组件
-- 只做「时辰」映射（两小时一档），不涉及农历/干支；那些需要查表，另起模块。
-- 时区按中国 UTC+8 计算，与系统时区无关（可用 offset 覆盖）。
local M = {}

-- 十二时辰，0 = 子（23:00–00:59）… 11 = 亥（21:00–22:59）。
local SHICHEN = { "子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥" }
-- 每个时辰分「初 / 正」两半，各一小时：初 = 前一个整点小时，正 = 后一个小时。
local HALF = { "初", "正" }

--- 取指定时区偏移（小时）的「墙上时间」表。用 UTC 字段 + 偏移，绕开系统时区。
---@param offset integer 相对 UTC 的小时数，中国 = 8
---@return table
local function wall_clock(offset)
  return os.date("!*t", os.time() + offset * 3600)
end

--- 小时 → 时辰下标（0=子 … 11=亥）。子时跨 23:00–00:59，其余每两小时一档。
---@param hour integer 0-23
---@return integer 0..11
local function index_of(hour)
  return math.floor(((hour + 1) % 24) / 2)
end

--- 把 0–23 的小时映射成时辰字符串。纯函数，方便测试。
---@param hour integer 0-23
---@param half? boolean true 输出「申初/申正」，否则输出「申时」
---@return string
function M.of_hour(hour, half)
  hour = hour % 24
  local name = SHICHEN[index_of(hour) + 1]
  if half then
    return name .. HALF[(hour + 1) % 2 + 1]
  end
  return name .. "時"
end

--- 小时 → 时辰下标（0=子 … 11=亥）。纯函数，方便测试。
---@param hour integer 0-23
---@return integer 0..11
function M.index_of_hour(hour)
  return index_of(hour % 24)
end

--- 取有效时区偏移：优先显式传参，否则读 config.offset（默认 UTC+8）。
---@param opts? { offset?: number }
---@return number
local function effective_offset(opts)
  if opts and opts.offset ~= nil then
    return opts.offset
  end
  local ok, cfg = pcall(require, "loong.config")
  if ok and type(cfg.get().offset) == "number" then
    return cfg.get().offset
  end
  return 8
end

--- 当前时辰下标（0=子 … 11=亥），按配置偏移或指定偏移计算。
---@param opts? { offset?: number }
---@return integer 0..11
function M.index(opts)
  return index_of(wall_clock(effective_offset(opts)).hour)
end

--- 当前时辰字符串，例如「申时」或「申初」。
---@param opts? { offset?: number, half?: boolean }
---@return string
function M.shichen_str(opts)
  opts = opts or {}
  local t = wall_clock(effective_offset(opts))
  return M.of_hour(t.hour, opts.half)
end

--- lualine 组件：返回当前时辰。用法 `lualine_z = { require("loong.clock").shichen() }`。
---@param opts? { offset?: integer, half?: boolean }
---@return fun(): string
function M.shichen(opts)
  return function()
    return M.shichen_str(opts)
  end
end

return M
