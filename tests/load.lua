-- 加载冒烟：三种变体都能加载，关键组有前景色，terminal 16 色写全。
-- 用法（仓库根目录）：nvim --headless --clean -l tests/load.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local t = dofile("tests/helpers.lua")

-- loong 会改全局 'winborder'：切走配色时必须还原成加载前的值，这里先记下来。
local winborder_before = vim.o.winborder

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
  -- snacks notifier：跟其它浮窗用同一套色，而不是 snacks 默认的 Normal 底 + Diagnostic 边框
  t.eq(
    vim.api.nvim_get_hl(0, { name = "SnacksNotifierInfo" }).bg,
    vim.api.nvim_get_hl(0, { name = "NormalFloat" }).bg,
    v.name .. " 通知底色应与 NormalFloat 一致"
  )
  t.eq(fg("SnacksNotifierBorderWarn"), fg("FloatBorder"), v.name .. " 通知边框应跟浮窗边框同色")
  t.eq(fg("SnacksNotifierTitleInfo"), fg("FloatTitle"), v.name .. " 通知标题应跟浮窗标题同色")
  t.eq(fg("SnacksNotifierIconError"), fg("DiagnosticError"), v.name .. " 通知图标保留 error 语义色")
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

-- snacks dashboard: dashboard = false 是用户明确关掉启动页，不能当成「没配」重建
local logo = require("loong.logo")
package.loaded["snacks"] = { config = { dashboard = false } }
logo.apply_default()
t.eq(package.loaded["snacks"].config.dashboard, false, "dashboard = false 不应被重建")
package.loaded["snacks"] = { config = { dashboard = { preset = { header = "my header" } } } }
logo.apply_default()
t.eq(package.loaded["snacks"].config.dashboard.preset.header, "my header", "用户自己的 header 不应被替换")
t.ok(
  not pcall(vim.api.nvim_get_autocmds, { group = "LoongLogoDefault" }),
  "自定义 header 后不该继续挂等 snacks 的 autocmd"
)
package.loaded["snacks"] = nil

-- 印章：seal = false 才能关掉（LazyVim 默认的 lualine_a = { "mode" } 与 opt-out 不可区分）
local lualine = require("loong.lualine")
cfg.set("seal", false)
t.eq(lualine.with_seal({}).sections, nil, "seal=false 时 with_seal 不该塞印章")
cfg.set("seal", true)
t.ok(type(lualine.with_seal({}).sections.lualine_a[1]) == "function", "seal=true 时 with_seal 放印章")
local seal_a = lualine.with_seal({ sections = { lualine_a = { "mode" } } }).sections.lualine_a
t.ok(type(seal_a[1]) == "function", '默认的 { "mode" } 会被换成印章')
pcall(cmd.run, "seal")
t.eq(cfg.get().seal, false, ":Loong seal 应能关掉")
pcall(cmd.run, "seal")
t.eq(cfg.get().seal, true, ":Loong seal 应能打开")

-- seal = false 时 apply_default 要把之前放进去的印章换回 "mode"（否则要重启 lualine）
local fake_cfg = { sections = { lualine_a = { lualine.mode_seal() } } }
package.loaded["lualine"] = {
  get_config = function()
    return fake_cfg
  end,
  setup = function() end,
}
cfg.set("seal", false)
lualine.apply_default()
t.eq(fake_cfg.sections.lualine_a[1], "mode", "seal=false 时 apply_default 把印章换回 mode")
cfg.set("seal", true)
lualine.apply_default()
t.ok(type(fake_cfg.sections.lualine_a[1]) == "function", "seal=true 时 apply_default 放回印章")
package.loaded["lualine"] = nil

-- load() 开头的 `hi clear` 会把 lualine 自己生成的 lualine_a_normal 等组一起清掉；
-- lualine 只在 ColorScheme 事件里重建，而 `:Loong` 的各种开关走的是 load()（不触发
-- ColorScheme），所以即使段配置已经就绪也必须 setup 一次，否则状态栏整片失去颜色。
local setup_calls = 0
local ready_cfg = {
  sections = { lualine_a = { lualine.mode_seal() }, lualine_z = { lualine.clock() } },
}
package.loaded["lualine"] = {
  get_config = function()
    return ready_cfg
  end,
  setup = function()
    setup_calls = setup_calls + 1
  end,
}
lualine.apply_default()
t.eq(setup_calls, 1, "段配置已就绪时 apply_default 仍要 setup（重建 hi clear 掉的组）")
package.loaded["lualine"] = nil

-- styles{} 的显式字段优先：:Loong italic_comments 必须改真正生效的那一层
cfg.setup({ styles = { comments = { italic = true } } })
pcall(cmd.run, "italic_comments")
t.eq(cfg.get().styles.comments.italic, false, ":Loong italic_comments 改的是 styles.comments.italic")
t.eq(cfg.get().italic_comments, true, "styles 生效时不该动旧键 italic_comments")
pcall(cmd.run, "italic_comments")
t.eq(cfg.get().styles.comments.italic, true, ":Loong italic_comments 能翻回去")
cfg.set("styles", {})

-- 切到别的配色：loong 改过的 fillchars / 'winborder' / pane 框都要收干净
vim.cmd("colorscheme loong")
vim.o.laststatus = 2
vim.o.cmdheight = 1
vim.o.showtabline = 2
vim.cmd("silent! only")
vim.cmd("vsplit")
local winsep = require("loong.winsep")
winsep.setup(
  { pane_frame = true, pane_frame_mode = "flash", pane_frame_edges = "screen", frame_corner = "meander" },
  require("loong.colors").get()
)
winsep.update()
local function frame_count()
  local n = 0
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(w).relative ~= "" then
      n = n + 1
    end
  end
  return n
end
t.eq(frame_count(), 4, "切配色前 pane 框应已画出")
t.ok(vim.o.fillchars:find("vert:║", 1, true) ~= nil, "切配色前 fillchars 是回纹")
vim.cmd("colorscheme default")
vim.wait(100)
t.eq(vim.g.colors_name, "default", "切到 default 配色")
t.eq(frame_count(), 0, "切走配色后 pane 框浮窗应被收掉")
t.ok(vim.o.fillchars:find("vert:║", 1, true) == nil, "切走配色后 fillchars 不应残留回纹")
t.eq(vim.o.winborder, winborder_before, "切走配色后 'winborder' 应还原")

-- 切到会自己设置 fillchars / winborder 的配色时，新配色设置的值不能被 loong 的清理覆盖
local fake_dir = vim.fn.tempname()
vim.fn.mkdir(fake_dir .. "/colors", "p")
vim.fn.writefile({
  "vim.g.colors_name = 'othertest'",
  "vim.o.fillchars = 'eob: ,vert:│'",
  "vim.o.winborder = 'single'",
}, fake_dir .. "/colors/othertest.lua")
vim.opt.rtp:append(fake_dir)
vim.cmd("colorscheme loong")
vim.cmd("colorscheme othertest")
t.eq(vim.g.colors_name, "othertest", "切到自定义配色")
t.ok(vim.o.fillchars:find("vert:│", 1, true) ~= nil, "新配色的 fillchars 应保留")
t.eq(vim.o.winborder, "single", "新配色的 winborder 应保留")
vim.opt.rtp:remove(fake_dir)
vim.fn.delete(fake_dir, "rf")

-- 切走配色后，等 snacks / lualine 的 autocmd 也要撤掉
package.loaded["snacks"] = nil
package.loaded["lualine"] = nil
require("loong.logo").apply_default()
require("loong.lualine").apply_default()
t.ok(pcall(vim.api.nvim_get_autocmds, { group = "LoongLogoDefault" }), "logo 等待组应在")
t.ok(pcall(vim.api.nvim_get_autocmds, { group = "LoongLualineDefault" }), "lualine 等待组应在")
vim.cmd("colorscheme default")
t.ok(not pcall(vim.api.nvim_get_autocmds, { group = "LoongLogoDefault" }), "切走后 logo 等待组应撤掉")
t.ok(not pcall(vim.api.nvim_get_autocmds, { group = "LoongLualineDefault" }), "切走后 lualine 等待组应撤掉")

-- preset = false 是用户明确关掉 dashboard 预设，不能被当成「没配」
package.loaded["snacks"] = { config = { dashboard = { preset = false } } }
require("loong.logo").apply_default()
t.eq(package.loaded["snacks"].config.dashboard.preset, false, "dashboard.preset = false 不应被重建")
package.loaded["snacks"] = nil

-- `:colorscheme` 失败（E185 等）：ColorSchemePre 已经清理、ColorScheme 不会触发，
-- 界面还停在 loong 上，所以盒线 / 'winborder' / pane 框都得被补回来。
vim.cmd("colorscheme loong")
local healed_winborder = vim.o.winborder
t.ok(vim.o.fillchars:find("vert:║", 1, true) ~= nil, "前置：回到 loong 后 fillchars 是回纹")
t.ok(pcall(vim.api.nvim_get_autocmds, { group = "LoongPaneFrame" }), "前置：回到 loong 后 pane 框 autocmd 在")
t.ok(not pcall(vim.cmd, "colorscheme no_such_scheme_xyz"), ":colorscheme 不存在的配色应报错")
vim.wait(50) -- 兜底是 vim.schedule 的
t.eq(vim.g.colors_name, "loong", "失败的 :colorscheme 不改变 colors_name")
t.ok(vim.o.fillchars:find("vert:║", 1, true) ~= nil, "失败的 :colorscheme 之后盒线应被补回")
t.eq(vim.o.winborder, healed_winborder, "失败的 :colorscheme 之后 'winborder' 应被补回")
t.ok(pcall(vim.api.nvim_get_autocmds, { group = "LoongPaneFrame" }), "失败的 :colorscheme 之后 pane 框 autocmd 应被补回")

-- 切走配色之后，已经排进队列的「等 snacks」retry 不能再往 snacks 里写 loong logo
vim.cmd("colorscheme loong")
package.loaded["snacks"] = nil
require("loong.logo").apply_default() -- snacks 还没加载：挂上等待组
vim.api.nvim_exec_autocmds("User", { pattern = "LazyLoad" }) -- retry 已经 vim.schedule 了
vim.cmd("colorscheme default") -- 同一个 tick 里切走
local late_snacks = { config = {} }
package.loaded["snacks"] = late_snacks -- snacks 现在才「加载完」
vim.wait(50)
t.ok(late_snacks.config.dashboard == nil, "切走配色后，排队中的 retry 不该再写入 loong logo")
package.loaded["snacks"] = nil

t.done("tests/load.lua")
