-- 三种运行模式（theme / colorscheme / components）与独立组件开关验证。
-- 用法（仓库根目录）：nvim --headless --clean -l tests/modes.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local t = dofile("tests/helpers.lua")

local loong = require("loong")
local cfg = require("loong.config")
local cmd = require("loong.command")
local components = require("loong.components")

local orig_fillchars = vim.o.fillchars
local orig_winborder = vim.o.winborder

local function hl(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local function make_lazyvim_clock()
  return function()
    return "x 12:34"
  end
end

-- 准备两个外部测试配色，用来验证纯组件模式跟随当前 colorscheme
local ext_dir = vim.fn.tempname()
vim.fn.mkdir(ext_dir .. "/colors", "p")
vim.fn.writefile({
  "vim.cmd('hi clear')",
  "vim.g.colors_name = 'extone'",
  "vim.api.nvim_set_hl(0, 'Normal', { fg = '#EEEEEE', bg = '#101014' })",
  "vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#11AA22', bg = '#222233' })",
  "vim.api.nvim_set_hl(0, 'WinSeparator', { fg = '#445566', bg = '#101014' })",
}, ext_dir .. "/colors/extone.lua")
vim.fn.writefile({
  "vim.cmd('hi clear')",
  "vim.g.colors_name = 'exttwo'",
  "vim.api.nvim_set_hl(0, 'Normal', { fg = '#DDDDDD', bg = '#08080A' })",
  "vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#CC33DD', bg = '#181820' })",
  "vim.api.nvim_set_hl(0, 'WinSeparator', { fg = '#778899', bg = '#08080A' })",
}, ext_dir .. "/colors/exttwo.lua")
vim.fn.writefile({
  "vim.cmd('hi clear')",
  "vim.g.colors_name = 'extnofg'",
  "vim.api.nvim_set_hl(0, 'Normal', { fg = '#EEEEEE', bg = '#101010' })",
  "vim.api.nvim_set_hl(0, 'FloatBorder', {})",
  "vim.api.nvim_set_hl(0, 'WinSeparator', { fg = '#334455', bg = '#101010' })",
  "vim.api.nvim_set_hl(0, 'Title', { fg = '#FFAA00' })",
}, ext_dir .. "/colors/extnofg.lua")
vim.fn.writefile({
  "vim.cmd('hi clear')",
  "vim.g.colors_name = 'extcustom'",
  "vim.o.fillchars = 'eob: ,vert:│'",
  "vim.o.winborder = 'single'",
  "vim.api.nvim_set_hl(0, 'Normal', { fg = '#EEEEEE', bg = '#121212' })",
  "vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#22BBCC' })",
  "vim.api.nvim_set_hl(0, 'WinSeparator', { fg = '#556677' })",
}, ext_dir .. "/colors/extcustom.lua")
vim.opt.rtp:append(ext_dir)

-----------------------------------------------------------------------
-- 1. 默认配置
-----------------------------------------------------------------------
t.eq(cfg.defaults.mode, "theme", "默认 mode 应为 theme")
t.eq(cfg.defaults.seal, true, "seal 默认开启")
t.eq(cfg.defaults.clock, true, "clock 默认开启")
t.eq(cfg.defaults.logo, true, "logo 默认开启")

-----------------------------------------------------------------------
-- 2. colorscheme 模式（纯配色，不触碰任何组件）
-----------------------------------------------------------------------
--- 构造贴近真实 lualine 的 mock：get_config() 与 setup() 均做 deepcopy，
--- 专门捕获依赖表对象身份的还原缺陷。
local function install_lualine_mock(initial_cfg)
  local stored = vim.deepcopy(initial_cfg)
  package.loaded["lualine"] = {
    get_config = function()
      return vim.deepcopy(stored)
    end,
    setup = function(c)
      stored = vim.deepcopy(c)
    end,
  }
  return function()
    return stored
  end
end

local lazy_clock = make_lazyvim_clock()
local get_lualine_cfg = install_lualine_mock({
  sections = { lualine_a = { "mode" }, lualine_z = { lazy_clock } },
})
local fake_snacks = { config = {} }
package.loaded["snacks"] = fake_snacks

cfg.reset()
loong.setup({ mode = "colorscheme" })
t.eq(vim.g.colors_name, "loong", "colorscheme 模式应加载 loong 配色")
t.ok(hl("Normal").fg ~= nil, "colorscheme 模式应设置高亮")
t.ok(vim.g.terminal_color_0 ~= nil, "colorscheme 模式应写入 terminal 色")
t.eq(components.is_active(), false, "colorscheme 模式组件层应停用")
t.eq(vim.o.fillchars, orig_fillchars, "colorscheme 模式不应改 fillchars")
t.eq(vim.o.winborder, orig_winborder, "colorscheme 模式不应改 winborder")
t.ok(
  not pcall(vim.api.nvim_get_autocmds, { group = "LoongPaneFrame" }),
  "colorscheme 模式不应注册 pane_frame autocmd"
)
t.eq(get_lualine_cfg().sections.lualine_a[1], "mode", "colorscheme 模式不应替换 lualine_a")
t.eq(get_lualine_cfg().sections.lualine_z[1], lazy_clock, "colorscheme 模式不应替换 lualine_z")
t.eq(fake_snacks.config.dashboard, nil, "colorscheme 模式不应写入 snacks dashboard")

-- 在 colorscheme 模式下调 `:Loong pane_frame` 不应画出框或启组件
pcall(cmd.run, "pane_frame")
t.ok(
  not pcall(vim.api.nvim_get_autocmds, { group = "LoongPaneFrame" }),
  "colorscheme 模式下 :Loong pane_frame 不应激活浮窗框"
)
cfg.set("pane_frame", true)

-----------------------------------------------------------------------
-- 3. theme 模式（整体：配色 + 组件，且组件使用 loong 色板）
-----------------------------------------------------------------------
pcall(cmd.run, "mode theme")
t.eq(cfg.get().mode, "theme", ":Loong mode theme 应切换模式")
t.eq(vim.g.colors_name, "loong", "theme 模式应保持 loong 配色")
t.eq(components.is_active(), true, "theme 模式组件层应激活")
t.eq(components.uses_loong_palette(), true, "theme 模式组件应绑定 loong 色板")
t.ok(vim.o.fillchars:find("vert:║", 1, true) ~= nil, "theme 模式应写入回纹盒线")
t.eq(vim.o.winborder, "rounded", "theme 模式应设置 winborder")

local loong_pal = require("loong.colors").get()
t.eq(
  hl("LoongPaneFrame").fg,
  tonumber(loong_pal.border_active:sub(2), 16),
  "theme 模式 LoongPaneFrame 使用 loong 点缀色"
)
t.ok(type(get_lualine_cfg().sections.lualine_a[1]) == "function", "theme 模式启用印章")
t.ok(
  type(get_lualine_cfg().sections.lualine_z[1]) == "table"
    and get_lualine_cfg().sections.lualine_z[1].__loong_clock == true,
  "theme 模式启用时辰"
)
local theme_clock_color = get_lualine_cfg().sections.lualine_z[1].color()
t.ok(type(theme_clock_color) == "table" and theme_clock_color.bg ~= nil, "theme 模式时辰使用 loong 配色")
t.eq(fake_snacks.config.dashboard.preset.header, require("loong.logo").art, "theme 模式写入盘龙 logo")

-- 从 theme 切回 colorscheme：在 deepcopy mock 下仍必须精确还原 lualine 印章与时辰
pcall(cmd.run, "mode colorscheme")
t.eq(vim.g.colors_name, "loong", "切回 colorscheme 后仍为 loong 配色")
t.eq(components.is_active(), false, "切回 colorscheme 后组件层停用")
t.eq(vim.o.fillchars, orig_fillchars, "切回 colorscheme 后 fillchars 还原")
t.eq(vim.o.winborder, orig_winborder, "切回 colorscheme 后 winborder 还原")
t.eq(get_lualine_cfg().sections.lualine_a[1], "mode", "切回 colorscheme 后印章还原为 mode")
t.eq(get_lualine_cfg().sections.lualine_z[1], lazy_clock, "切回 colorscheme 后时辰还原为原时钟")
t.eq(fake_snacks.config.dashboard, nil, "切回 colorscheme 后从 nil 自建的 dashboard 表应精确还原为 nil")

-- 切走外部配色同样应通过 deepcopy mock 精确还原 lualine_z
pcall(cmd.run, "mode theme")
t.ok(get_lualine_cfg().sections.lualine_z[1].__loong_auto_clock == true, "前置：theme 模式已自动注入时辰")
vim.cmd("colorscheme default")
t.eq(get_lualine_cfg().sections.lualine_a[1], "mode", "切走配色后印章应还原为 mode")
t.eq(get_lualine_cfg().sections.lualine_z[1], lazy_clock, "切走配色后时辰应还原为原时钟（deepcopy 下不泄漏）")

-----------------------------------------------------------------------
-- 4. components 模式（纯组件，不覆盖用户配色，高亮跟随当前 colorscheme）
-----------------------------------------------------------------------
cfg.reset()
fake_snacks = { config = {} }
package.loaded["snacks"] = fake_snacks
get_lualine_cfg = install_lualine_mock({
  sections = { lualine_a = { "mode" }, lualine_z = { lazy_clock } },
})

vim.cmd("colorscheme extone")
t.eq(vim.g.colors_name, "extone", "前置：已切到外部配色 extone")
loong.setup({ mode = "components" })

t.eq(vim.g.colors_name, "extone", "components 模式不应覆盖用户 colorscheme")
t.eq(components.is_active(), true, "components 模式组件层激活")
t.eq(components.uses_loong_palette(), false, "components 模式不绑定 loong 色板")
t.eq(hl("WinSeparator").fg, 0x445566, "components 模式不应覆写用户的 WinSeparator")
t.eq(hl("LoongPaneFrame").fg, 0x11AA22, "components 模式 LoongPaneFrame 跟随当前配色 FloatBorder")
t.eq(hl("LoongPaneFrame").bg, nil, "components 模式 LoongPaneFrame 不应带走 FloatBorder 的背景色")
t.ok(vim.o.fillchars:find("vert:║", 1, true) ~= nil, "components 模式启用盒线")
t.eq(vim.o.winborder, "rounded", "components 模式启用 winborder")
t.ok(type(get_lualine_cfg().sections.lualine_a[1]) == "function", "components 模式启用印章")
t.ok(
  type(get_lualine_cfg().sections.lualine_z[1]) == "table"
    and get_lualine_cfg().sections.lualine_z[1].__loong_clock == true,
  "components 模式启用时辰"
)
t.eq(
  get_lualine_cfg().sections.lualine_z[1].color(),
  nil,
  "components 模式时辰返回 nil，跟随用户 lualine 主题"
)
t.eq(fake_snacks.config.dashboard.preset.header, require("loong.logo").art, "components 模式写入盘龙 logo")

-- 在 components 模式下执行组件命令，不能把用户配色冲成 loong
pcall(cmd.run, "border ice")
t.eq(vim.g.colors_name, "extone", "components 模式下 :Loong border 不应改写 colorscheme")
t.ok(vim.o.fillchars:find("vert:┊", 1, true) ~= nil, "components 模式下 :Loong border 生效")
t.eq(hl("WinSeparator").fg, 0x445566, "components 模式下 :Loong border 不应覆写 WinSeparator")

-- 在 components 模式下执行配色专属命令，只更新配置、不覆写当前配色
pcall(cmd.run, "variant blade")
t.eq(vim.g.colors_name, "extone", "components 模式下 :Loong variant 不应覆盖当前配色")

-- 切换另一个外部配色 exttwo：组件保留，且 LoongPaneFrame / LoongWinSepActive 自动跟随新配色
pcall(cmd.run, "active_border")
vim.cmd("colorscheme exttwo")
t.eq(vim.g.colors_name, "exttwo", "切到外部配色 exttwo")
t.eq(components.is_active(), true, "components 模式下切走配色不撤掉组件")
t.ok(pcall(vim.api.nvim_get_autocmds, { group = "LoongPaneFrame" }), "切到 exttwo 后 pane_frame 仍在")
t.eq(hl("WinSeparator").fg, 0x778899, "exttwo 的 WinSeparator 不应被 loong 覆写")
t.eq(hl("LoongPaneFrame").fg, 0xCC33DD, "切到 exttwo 后 LoongPaneFrame 自动跟随新配色")
t.eq(hl("LoongWinSepActive").fg, 0xCC33DD, "切到 exttwo 后 LoongWinSepActive 自动跟随新配色")

-- components 模式下实际分屏画出 pane_frame：走真实切窗路径（vsplit 切到新窗口），且高亮保持外部配色
vim.cmd("silent! only")
local before_split = vim.api.nvim_get_current_win()
vim.cmd("vsplit")
t.ok(vim.api.nvim_get_current_win() ~= before_split, "vsplit 应切到新窗口")
require("loong.winsep").update()
local float_wins = 0
for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
  if vim.api.nvim_win_get_config(w).relative ~= "" then
    float_wins = float_wins + 1
  end
end
t.eq(float_wins, 4, "components 模式下真实切窗应画出 4 条聚焦 pane 边框")
t.eq(hl("LoongPaneFrame").fg, 0xCC33DD, "重绘后 LoongPaneFrame 仍保持外部配色而非回退 loong 色板")
require("loong.winsep").clear()
vim.cmd("silent! only")

-- FloatBorder 无 fg 的外部配色：LoongPaneFrame 与 LoongWinSepActive 必须取同一色源（WinSeparator）
vim.cmd("colorscheme extnofg")
t.eq(hl("LoongPaneFrame").fg, 0x334455, "FloatBorder 无 fg 时 LoongPaneFrame 回退 WinSeparator")
t.eq(
  hl("LoongWinSepActive").fg,
  hl("LoongPaneFrame").fg,
  "components 模式下活动分隔线与聚焦框应取同一焦点色"
)

-- 外部配色自己写 fillchars / winborder：components 模式下自动重建组件边框，停用时还原到新配色的值
vim.cmd("colorscheme extcustom")
t.ok(vim.o.fillchars:find("vert:┊", 1, true) ~= nil, "外部配色覆写 fillchars 后组件应重建盒线")
t.eq(vim.o.winborder, "rounded", "外部配色覆写 winborder 后组件应重建 winborder")
t.eq(hl("LoongPaneFrame").fg, 0x22BBCC, "extcustom 的 LoongPaneFrame 应跟随其 FloatBorder")
components.teardown()
t.ok(vim.o.fillchars:find("vert:│", 1, true) ~= nil, "teardown 应还原为 extcustom 的 fillchars")
t.eq(vim.o.winborder, "single", "teardown 应还原为 extcustom 的 winborder")
loong.setup({ mode = "components", border = "ice", winborder = "rounded" })

-- components 模式经 :colorscheme loong：不残留 loong_accent，再切走仍保留组件
vim.cmd("colorscheme loong")
t.eq(vim.g.colors_name, "loong", "components 模式下可手动 :colorscheme loong")
t.ok(
  not pcall(vim.api.nvim_get_autocmds, { group = "loong_accent" }),
  "components 模式经 :colorscheme loong 不应残留 loong_accent 监视器"
)
t.eq(components.uses_loong_palette(), false, "components 模式下即使配色为 loong 仍保持独立组件模式")
vim.cmd("colorscheme exttwo")
t.eq(components.is_active(), true, "components 模式经 :colorscheme loong 再切走后组件仍保留")
t.eq(hl("LoongPaneFrame").fg, 0xCC33DD, "再切到 exttwo 后 LoongPaneFrame 自动更新")

-- winborder = false（含 :Loong winborder false 命令）关闭后再重新开启，应精确还原
pcall(cmd.run, "winborder false")
t.eq(cfg.get().winborder, false, ":Loong winborder false 应把配置设为 false")
t.eq(vim.o.winborder, "single", "winborder = false 应还原当前基准 winborder")
loong.setup({ mode = "components", winborder = "double" })
t.eq(vim.o.winborder, "double", "重新开启 winborder = double 生效")
loong.setup({ mode = "components", winborder = false })
t.eq(vim.o.winborder, "single", "重新开启后再关闭应还原回原基准")
loong.setup({ mode = "components", winborder = "rounded" })

-- theme -> components -> theme 往返
loong.setup({ mode = "theme" })
t.eq(components.uses_loong_palette(), true, "往返起点：theme 模式绑定 loong 色板")
t.ok(loong.active_palette() ~= nil, "theme 模式 active_palette 存在")
pcall(cmd.run, "mode components")
t.eq(components.uses_loong_palette(), false, "theme -> components 解绑 loong 色板")
t.eq(loong.active_palette(), nil, "切到 components 模式后 active_palette 应清空，不残留旧色板")
t.eq(get_lualine_cfg().sections.lualine_z[1].color(), nil, "切到 components 后时辰停止强制上色")
pcall(cmd.run, "mode theme")
t.eq(components.uses_loong_palette(), true, "components -> theme 重新绑定 loong 色板")
t.ok(loong.active_palette() ~= nil, "切回 theme 模式后 active_palette 恢复")
t.ok(
  type(get_lualine_cfg().sections.lualine_z[1].color()) == "table",
  "切回 theme 后时辰恢复 loong 点缀色"
)
vim.cmd("colorscheme exttwo")
loong.setup({ mode = "components" })

-----------------------------------------------------------------------
-- 5. 独立组件开关：clock / logo / seal 均可单独开关并精确还原（deepcopy mock 下验证）
-----------------------------------------------------------------------
pcall(cmd.run, "clock")
t.eq(cfg.get().clock, false, ":Loong clock 应关掉时辰")
t.eq(get_lualine_cfg().sections.lualine_z[1], lazy_clock, "clock = false 应还原原时钟")
pcall(cmd.run, "clock")
t.eq(cfg.get().clock, true, ":Loong clock 应重新打开时辰")
t.ok(
  type(get_lualine_cfg().sections.lualine_z[1]) == "table"
    and get_lualine_cfg().sections.lualine_z[1].__loong_clock == true,
  "clock = true 应放回时辰"
)

pcall(cmd.run, "logo")
t.eq(cfg.get().logo, false, ":Loong logo 应关掉盘龙")
t.eq(fake_snacks.config.dashboard, nil, "logo = false 应将自建的 dashboard 表精确还原为 nil")
pcall(cmd.run, "logo")
t.eq(cfg.get().logo, true, ":Loong logo 应重新打开盘龙")
t.eq(fake_snacks.config.dashboard.preset.header, require("loong.logo").art, "logo = true 应写回盘龙")

-- 用户按 README 手动配置的 lualine.clock() 与 mode_seal() 绝不能被 clock=false / teardown 清掉
components.teardown()
cfg.reset()
local manual_clock = require("loong.lualine").clock({ half = true })
local manual_seal = require("loong.lualine").mode_seal()
local get_manual_cfg = install_lualine_mock({
  sections = { lualine_a = { manual_seal }, lualine_z = { manual_clock } },
})
loong.setup({ mode = "theme" })
t.eq(get_manual_cfg().sections.lualine_z[1][1], manual_clock[1], "theme 加载不应覆盖用户手动 clock()")
pcall(cmd.run, "seal")
t.eq(get_manual_cfg().sections.lualine_a[1], manual_seal, "seal = false 不应改掉用户手动 mode_seal()")
pcall(cmd.run, "seal")
pcall(cmd.run, "clock")
t.eq(get_manual_cfg().sections.lualine_z[1][1], manual_clock[1], "clock = false 不应删掉用户手动 clock()")
pcall(cmd.run, "mode colorscheme")
t.eq(get_manual_cfg().sections.lualine_z[1][1], manual_clock[1], "切到 colorscheme 模式不应删掉用户手动 clock()")
t.eq(get_manual_cfg().sections.lualine_a[1], manual_seal, "切到 colorscheme 模式不应改掉用户手动 mode_seal()")
loong.setup({ mode = "theme" })
vim.cmd("colorscheme default")
t.eq(get_manual_cfg().sections.lualine_z[1][1], manual_clock[1], "切走配色不应删掉用户手动 clock()")
t.eq(get_manual_cfg().sections.lualine_a[1], manual_seal, "切走配色不应改掉用户手动 mode_seal()")

-- lualine 迟到加载期间改开关：retry 必须按最新配置生效（关掉不再装、打开能装上）
components.teardown()
cfg.reset()
package.loaded["lualine"] = nil
loong.setup({ mode = "theme" }) -- lualine 未加载，挂上等待组
pcall(cmd.run, "seal") -- 期间关掉印章（seal = false）
local get_late_off = install_lualine_mock({
  sections = { lualine_a = { "mode" }, lualine_z = { lazy_clock } },
})
vim.api.nvim_exec_autocmds("User", { pattern = "LazyLoad" })
vim.wait(50)
t.eq(get_late_off().sections.lualine_a[1], "mode", "等待期间关掉 seal，lualine 迟到加载后不应装上印章")
t.ok(
  type(get_late_off().sections.lualine_z[1]) == "table"
    and get_late_off().sections.lualine_z[1].__loong_clock == true,
  "等待期间未关 clock，lualine 迟到加载后仍应装上时辰"
)

-- 反向：先 seal=false 启动，等待期间再打开 seal，lualine 迟到加载后应装上印章
components.teardown()
cfg.reset()
package.loaded["lualine"] = nil
loong.setup({ mode = "theme", seal = false })
pcall(cmd.run, "seal") -- 期间打开印章（seal = true）
local get_late_on = install_lualine_mock({
  sections = { lualine_a = { "mode" }, lualine_z = { lazy_clock } },
})
vim.api.nvim_exec_autocmds("User", { pattern = "LazyLoad" })
vim.wait(50)
t.ok(type(get_late_on().sections.lualine_a[1]) == "function", "等待期间打开 seal，lualine 迟到加载后应装上印章")

-- 显式以 clock = false, logo = false, seal = false 启动：全部不介入
components.teardown()
cfg.reset()
fake_snacks = { config = {} }
package.loaded["snacks"] = fake_snacks
get_lualine_cfg = install_lualine_mock({
  sections = { lualine_a = { "mode" }, lualine_z = { lazy_clock } },
})
loong.setup({ mode = "components", seal = false, clock = false, logo = false })
t.eq(get_lualine_cfg().sections.lualine_a[1], "mode", "seal = false 不替换 mode")
t.eq(get_lualine_cfg().sections.lualine_z[1], lazy_clock, "clock = false 不替换 lualine_z")
t.eq(fake_snacks.config.dashboard, nil, "logo = false 不写入 snacks")

-----------------------------------------------------------------------
-- 6. :checkhealth loong 在三种模式下均无 error / 误报 warn
-----------------------------------------------------------------------
local function check_health()
  local h = vim.health or require("vim.health")
  local out = {}
  local orig = { start = h.start, ok = h.ok, warn = h.warn, error = h.error, info = h.info }
  h.start = function() end
  h.ok = function(msg)
    out[#out + 1] = "ok " .. tostring(msg)
  end
  h.warn = function(msg)
    out[#out + 1] = "warn " .. tostring(msg)
  end
  h.error = function(msg)
    out[#out + 1] = "err " .. tostring(msg)
  end
  h.info = function(msg)
    out[#out + 1] = "info " .. tostring(msg)
  end
  local ok, err = pcall(require("loong.health").check)
  for k, v in pairs(orig) do
    h[k] = v
  end
  return ok, err, table.concat(out, "\n")
end

for _, m in ipairs({ "components", "colorscheme", "theme" }) do
  cfg.reset()
  if m == "components" then
    vim.cmd("colorscheme extone")
  end
  loong.setup({ mode = m })
  local ok, err, report = check_health()
  t.ok(ok, ("checkhealth (%s) 报错: %s"):format(m, tostring(err)))
  t.ok(report:find("info 模式: " .. m, 1, true) ~= nil, ("checkhealth 报告 mode=%s"):format(m))
  t.ok(report:find("err ", 1, true) == nil, ("checkhealth (%s) 不应有 error"):format(m))
  t.ok(report:find("warn ", 1, true) == nil, ("checkhealth (%s) 不应误报 warn: %s"):format(m, report))
end

-- pane_frame_mode = "off"（pane_frame 仍为默认 true）：:checkhealth 不应误报 LoongPaneFrame 未定义
cfg.reset()
loong.setup({ mode = "theme", pane_frame_mode = "off" })
local ok_off, err_off, report_off = check_health()
t.ok(ok_off, "checkhealth (pane_frame_mode=off) 报错: " .. tostring(err_off))
t.ok(
  report_off:find("warn ", 1, true) == nil,
  "pane_frame_mode = off 时 checkhealth 不应误报 warn: " .. report_off
)

-- 清理
package.loaded["lualine"] = nil
package.loaded["snacks"] = nil
vim.opt.rtp:remove(ext_dir)
vim.fn.delete(ext_dir, "rf")

t.done("tests/modes.lua")
