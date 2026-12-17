-- 时辰组件纯函数：十二时辰边界、初/正、时区偏移（UTC+8）。
-- 用法（仓库根目录）：nvim --headless --clean -l tests/clock.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local t = dofile("tests/helpers.lua")
local clock = require("loong.clock")

-- 0=子 … 11=亥；子时跨 23:00–00:59，其余每两小时一档。
local NAMES = { "子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥" }

--- 与实现同构的期望值（故意独立写一遍，别把实现抄进测试）
local function expected_index(hour)
  return math.floor(((hour % 24 + 1) % 24) / 2)
end

for hour = 0, 23 do
  local name = NAMES[expected_index(hour) + 1]
  t.eq(clock.index_of_hour(hour), expected_index(hour), ("index_of_hour(%d)"):format(hour))
  t.eq(clock.of_hour(hour), name .. "時", ("of_hour(%d)"):format(hour))
  -- 初 = 前一个整点（奇数小时），正 = 后一个小时（偶数小时）
  local half = (hour % 2 == 1) and "初" or "正"
  t.eq(clock.of_hour(hour, true), name .. half, ("of_hour(%d, half)"):format(hour))
end

-- 子时跨年：23 点与 0 点同属子时
t.eq(clock.index_of_hour(23), 0, "23 点属于子时")
t.eq(clock.index_of_hour(0), 0, "0 点属于子时")
t.eq(clock.of_hour(23), "子時", "23 点 = 子時")
t.eq(clock.of_hour(0), "子時", "0 点 = 子時")
t.eq(clock.of_hour(23, true), "子初", "23 点 = 子初")
t.eq(clock.of_hour(0, true), "子正", "0 点 = 子正")

-- 每档两小时：1 点起每两个整点进一档
t.eq(clock.index_of_hour(1), 1, "1 点 = 丑时")
t.eq(clock.index_of_hour(2), 1, "2 点 = 丑时")
t.eq(clock.index_of_hour(21), 11, "21 点 = 亥时")
t.eq(clock.index_of_hour(22), 11, "22 点 = 亥时")

-- 越界输入按 24 取模，不能返回 nil 或越界下标
t.eq(clock.of_hour(24), "子時", "of_hour(24) 回绕到子時")
t.eq(clock.index_of_hour(24), 0, "index_of_hour(24) 回绕到 0")
t.eq(clock.of_hour(25), "丑時", "of_hour(25) 回绕到丑時")
t.eq(clock.index_of_hour(-1), 0, "index_of_hour(-1) 回绕到子时")

-- 时区：默认 UTC+8，与系统时区无关；offset 可覆盖
local function expected_index_at(utc_hour, offset)
  return expected_index((utc_hour + offset) % 24)
end

local before = os.date("!*t").hour
t.eq(clock.index({ offset = 0 }), expected_index_at(before, 0), "index(offset=0) 用 UTC")
t.eq(clock.index({ offset = 8 }), expected_index_at(before, 8), "index(offset=8) 用 UTC+8")
t.eq(clock.shichen_str({ offset = 0 }), clock.of_hour(before), "shichen_str(offset=0) 用 UTC")
t.eq(clock.shichen_str({ offset = 0, half = true }), clock.of_hour(before, true), "shichen_str(offset=0, half)")
-- 跨午夜的那一分钟里 UTC 小时可能已经变了：只有前后一致才断言
if os.date("!*t").hour == before then
  t.eq(clock.index({ offset = 12 }), expected_index_at(before, 12), "index(offset=12)")
  t.eq(clock.index_of_hour(before), clock.index({ offset = 0 }), "index(offset=0) 与 index_of_hour 一致")
end
-- 默认就是 UTC+8
t.eq(clock.shichen_str(), clock.shichen_str({ offset = 8 }), "shichen_str() 默认 UTC+8")

-- lualine 组件：闭包返回当前时辰字符串
local comp = clock.shichen({ offset = 0 })
t.eq(type(comp), "function", "shichen() 返回函数")
t.eq(comp(), clock.of_hour(os.date("!*t").hour), "shichen() 组件输出当前时辰")

t.done("tests/clock.lua")
