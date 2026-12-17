-- 加载冒烟：三种变体都能加载，关键组有前景色，terminal 16 色写全。
-- 用法（仓库根目录）：nvim --headless --clean -l tests/load.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local t = dofile("tests/helpers.lua")

local function fg(name)
  return vim.api.nvim_get_hl(0, { name = name }).fg
end

local variants = {
  { cmd = "colorscheme loong", name = "loong" },
  { cmd = "colorscheme loong-blade", name = "loong-blade" },
  { cmd = "colorscheme loong-paper", name = "loong-paper" },
}

for _, v in ipairs(variants) do
  local ok, err = pcall(vim.cmd, v.cmd)
  t.ok(ok, v.cmd .. " 报错: " .. tostring(err))
  t.eq(vim.g.colors_name, v.name, v.name .. " colors_name")
  t.ok(fg("Normal") ~= nil, v.name .. " Normal 无前景色")
  t.ok(fg("Comment") ~= nil, v.name .. " Comment 无前景色")
  t.ok(fg("Keyword") ~= nil, v.name .. " Keyword 无前景色")
  t.ok(vim.g.terminal_color_0 ~= nil, v.name .. " terminal_color_0 未写入")
  t.ok(vim.g.terminal_color_15 ~= nil, v.name .. " terminal_color_15 未写入")
end

-- 回到默认变体，验证 fillchars 盒线 / 时辰组件 / 命令可用
vim.cmd("colorscheme loong")
t.eq(vim.o.background, "dark", "colorscheme loong 后 background")
t.ok(vim.o.fillchars:find("vert:", 1, true) ~= nil, "fillchars 没有 vert")
t.ok(type(require("loong.clock").shichen_str()) == "string", "时辰组件不可用")
local p = require("loong.colors").get()
t.ok(p.accent ~= nil, "colors.get() 没有 accent")
t.eq(p.bg, "#0B0B0D", "colors.get() 默认背景")

-- `:Loong` 子命令不应报错（notify 在 headless 下只打印）
local cmd = require("loong.command")
for _, args in ipairs({ "info", "reload", "pane_frame_edges shared", "pane_frame_edges screen" }) do
  local ok, err = pcall(cmd.run, args)
  t.ok(ok, (":Loong %s 报错: %s"):format(args, tostring(err)))
end

-- 冰裂纹：fillchars 换成断续线，切回 meander 能换回来
pcall(cmd.run, "border ice")
t.ok(vim.o.fillchars:find("vert:┊", 1, true) ~= nil, "border=ice 写入断续竖线")
t.ok(vim.o.fillchars:find("horiz:┄", 1, true) ~= nil, "border=ice 写入断续横线")
pcall(cmd.run, "border meander")
t.ok(vim.o.fillchars:find("vert:║", 1, true) ~= nil, "border=meander 换回双线")

-- 分隔线颜色：默认一律用主题色（active_border 默认关，不跟时辰点缀色走）；
-- gap 是实心条，字符格宽高 1:2，竖边必须用整块 █、横边用半块 ▄ 才一样粗。
local cfg = require("loong.config")
local pal = require("loong.colors").get()
t.eq(cfg.defaults.active_border, false, "active_border 默认应为 false")
pcall(cmd.run, "border gap")
local sep = vim.api.nvim_get_hl(0, { name = "WinSeparator" })
t.eq(sep.fg, tonumber(pal.border:sub(2), 16), "border=gap 时 WinSeparator 用暗胭脂")
t.ok(vim.o.fillchars:find("vert:█", 1, true) ~= nil, "border=gap 竖边用整块")
t.ok(vim.o.fillchars:find("horiz:▄", 1, true) ~= nil, "border=gap 横边用半块")
pcall(cmd.run, "active_border")
t.eq(cfg.get().active_border, true, ":Loong active_border 应能打开")
local act = vim.api.nvim_get_hl(0, { name = "LoongWinSepActive" })
t.eq(act.bg, sep.bg, "active_border 开时分隔条底色不能变成纯底色")
pcall(cmd.run, "active_border")
t.eq(cfg.get().active_border, false, ":Loong active_border 应能关回")
pcall(cmd.run, "border meander")

-- 背景切换后 reload 不能把 'background' 顶回去（:set bg=light -> paper 必须留在 paper）
vim.o.background = "light"
vim.wait(200, function()
  return vim.g.colors_name == "loong-paper"
end, 20)
t.eq(vim.g.colors_name, "loong-paper", "background=light 后变体")
pcall(cmd.run, "reload")
vim.wait(200)
t.eq(vim.g.colors_name, "loong-paper", ":Loong reload 后仍是 paper")
t.eq(vim.o.background, "light", ":Loong reload 后 background 仍是 light")

-- 深色变体同理：blade 是深色，reload 不该退回 default
vim.cmd("colorscheme loong-blade")
vim.wait(100)
pcall(cmd.run, "reload")
vim.wait(200)
t.eq(vim.g.colors_name, "loong-blade", ":Loong reload 后仍是 blade")
t.eq(vim.o.background, "dark", "blade 重载后 background 仍为 dark")

-- 显式 `:colorscheme loong` 就是「要深色默认」：即使当前 'background' 是 light，
-- 也要切回深色并把 'background' 同步成 dark（与 loong-blade 行为一致）。
-- 只有无参 `require("loong").load()` 才尊重当前 'background'（上一个用例）。
vim.cmd("colorscheme loong-paper")
vim.wait(200, function()
  return vim.g.colors_name == "loong-paper"
end, 20)
t.eq(vim.g.colors_name, "loong-paper", "colorscheme loong-paper 后变体")
vim.cmd("colorscheme loong")
vim.wait(300, function()
  return vim.o.background == "dark"
end, 20)
t.eq(vim.g.colors_name, "loong", ":colorscheme loong 在 light 下切回深色")
t.eq(vim.o.background, "dark", ":colorscheme loong 把 background 同步成 dark")

t.done("tests/load.lua")
