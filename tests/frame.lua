-- pane 边框几何：不盖 statusline / 命令行，矩形闭合，always 模式不压内容。
-- 用法（仓库根目录）：nvim --headless --clean -l tests/frame.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local t = dofile("tests/helpers.lua")
vim.cmd("colorscheme loong")

local winsep = require("loong.winsep")

local function floats()
  local out = {}
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    local c = vim.api.nvim_win_get_config(w)
    if c.relative ~= "" then
      out[#out + 1] = { win = w, row = c.row, col = c.col, w = c.width, h = c.height }
    end
  end
  return out
end

--- 所有「会被盖住就难看」的行：每个窗口的 statusline 行 + 命令行行
local function protected_rows()
  local rows = {}
  local lines, ch = vim.o.lines, vim.o.cmdheight
  if vim.o.laststatus == 3 then
    rows[lines - ch - 1] = "global statusline" -- 0-based
  elseif vim.o.laststatus ~= 0 then
    local wins = {}
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.api.nvim_win_get_config(w).relative == "" then
        wins[#wins + 1] = w
      end
    end
    if #wins > 1 then
      for _, w in ipairs(wins) do
        local pos = vim.api.nvim_win_get_position(w)
        rows[pos[1] + vim.api.nvim_win_get_height(w)] = "statusline"
      end
    end
  end
  for r = lines - ch, lines - 1 do
    rows[r] = "cmdline"
  end
  return rows
end

local function clear_winbars()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(w).relative == "" then
      vim.api.nvim_set_option_value("winbar", "", { win = w })
    end
  end
end

local function setup_layout(kind)
  clear_winbars()
  vim.cmd("silent! only")
  if kind == "hsplit" then
    vim.cmd("split")
  elseif kind == "vsplit" then
    vim.cmd("vsplit")
  else
    vim.cmd("vsplit")
    vim.cmd("split")
  end
  -- 聚焦最靠下 / 最靠右的窗口：它的顶边会撞上相邻窗口的 statusline
  local best
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local pos = vim.api.nvim_win_get_position(w)
    if not best then
      best = w
    else
      local bp = vim.api.nvim_win_get_position(best)
      if pos[1] > bp[1] or (pos[1] == bp[1] and pos[2] > bp[2]) then
        best = w
      end
    end
  end
  vim.api.nvim_set_current_win(best)
  return best
end

local function check_rect(label, mode, curwin, list)
  t.eq(#list, 4, label .. " 边框数量")
  local up, down, left, right
  for _, f in ipairs(list) do
    if f.h == 1 and (not up or f.row < up.row) then
      up = f
    end
    if f.h == 1 and (not down or f.row > down.row) then
      down = f
    end
    if f.w == 1 and (not left or f.col < left.col) then
      left = f
    end
    if f.w == 1 and (not right or f.col > right.col) then
      right = f
    end
  end
  t.ok(up and down and left and right, label .. " 缺少某条边")
  if not (up and down and left and right) then
    return
  end
  t.eq(up.col, left.col, label .. " 左上角列对齐")
  t.eq(up.col + up.w - 1, right.col, label .. " 右上角列对齐")
  t.eq(left.row, up.row + 1, label .. " 左边从上边下一行开始")
  t.eq(left.row + left.h - 1, down.row - 1, label .. " 左边到下边上一行结束")

  if mode == "always" then
    local pos = vim.api.nvim_win_get_position(curwin)
    -- 顶边要么落在上方闲置的分隔行（pos-1），要么占 pane 自己的首行 + winbar。
    t.ok(up.row == pos[1] or up.row == pos[1] - 1, label .. " always 顶边位置")
    if up.row == pos[1] then
      t.eq(vim.api.nvim_get_option_value("winbar", { win = curwin }), "%#Normal# ", label .. " always 应设 winbar")
    end
  end
end

local function other_real_win(cur)
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if w ~= cur and vim.api.nvim_win_get_config(w).relative == "" then
      return w
    end
  end
  return nil
end

--- 走真实切窗路径触发 flash：先落在相邻窗口调用 setup，再切回目标窗口并 update()。
local function setup_and_focus(target, opts)
  local prev = other_real_win(target)
  if prev and opts.pane_frame_mode == "flash" then
    vim.api.nvim_set_current_win(prev)
  end
  winsep.setup(opts, require("loong.colors").get())
  vim.api.nvim_set_current_win(target)
  winsep.update()
end

local combos = 0
for _, ls in ipairs({ 0, 1, 2, 3 }) do
  for _, ch in ipairs({ 0, 1 }) do
    for _, tabline in ipairs({ 1, 2 }) do
      for _, kind in ipairs({ "hsplit", "vsplit", "quad" }) do
        local mode = (combos % 2 == 0) and "flash" or "always"
        combos = combos + 1
        vim.o.laststatus = ls
        vim.o.cmdheight = ch
        vim.o.showtabline = tabline
        local label = ("ls=%d ch=%d tab=%d %s %s"):format(ls, ch, tabline, kind, mode)
        local cur = setup_layout(kind)
        setup_and_focus(cur, {
          pane_frame = true,
          pane_frame_mode = mode,
          pane_frame_edges = "screen",
          frame_corner = "meander",
        })
        local list = floats()
        local bad = protected_rows()
        for _, f in ipairs(list) do
          for r = f.row, f.row + f.h - 1 do
            t.ok(bad[r] == nil, ("%s: 边框盖住 %s（row=%d）"):format(label, tostring(bad[r]), r))
          end
        end
        check_rect(label, mode, cur, list)
        winsep.clear()
      end
    end
  end
end

-- shared 模式：只画真实窗间线，同样不能盖 statusline / 命令行
for _, ls in ipairs({ 0, 1, 2, 3 }) do
  for _, kind in ipairs({ "hsplit", "quad" }) do
    vim.o.laststatus = ls
    vim.o.cmdheight = 1
    vim.o.showtabline = 2
    local label = ("shared ls=%d %s"):format(ls, kind)
    local cur = setup_layout(kind)
    setup_and_focus(cur, {
      pane_frame = true,
      pane_frame_mode = "flash",
      pane_frame_edges = "shared",
      frame_corner = "meander",
    })
    local bad = protected_rows()
    for _, f in ipairs(floats()) do
      for r = f.row, f.row + f.h - 1 do
        t.ok(bad[r] == nil, ("%s: 边框盖住 %s（row=%d）"):format(label, tostring(bad[r]), r))
      end
    end
    winsep.clear()
  end
end

-- flash 模式：未切换真实窗口时 update() 不应凭空点亮；切换窗口后才点亮
vim.o.laststatus = 2
vim.o.cmdheight = 1
vim.o.showtabline = 2
local flash_cur = setup_layout("vsplit")
winsep.setup(
  { pane_frame = true, pane_frame_mode = "flash", pane_frame_edges = "screen", frame_corner = "meander" },
  require("loong.colors").get()
)
winsep.update()
t.eq(#floats(), 0, "flash 模式下未切窗调用 update() 不应画框")
local flash_other = other_real_win(flash_cur)
vim.api.nvim_set_current_win(flash_other)
winsep.update()
t.eq(#floats(), 4, "flash 模式下切换到另一真实窗口后应画出 4 条边框")
winsep.clear()

-- off：一条边都不画
vim.o.laststatus = 2
vim.o.cmdheight = 1
vim.o.showtabline = 2
setup_layout("hsplit")
winsep.setup(
  { pane_frame = false, pane_frame_mode = "off", pane_frame_edges = "screen", frame_corner = "meander" },
  require("loong.colors").get()
)
winsep.update()
t.eq(#floats(), 0, "pane_frame_mode = off 不应画边框")
winsep.clear()

-- 单窗口 / 只有浮窗时不画
vim.cmd("silent! only")
winsep.setup(
  { pane_frame = true, pane_frame_mode = "flash", pane_frame_edges = "screen", frame_corner = "meander" },
  require("loong.colors").get()
)
winsep.update()
t.eq(#floats(), 0, "单窗口不应画边框")

-- always 模式：浮窗（which-key / picker / LSP hover）抢焦点时不能拆框、不能还 winbar，
-- 否则占行没了、内容区先上跳一行，关掉浮窗再下跳一行。
vim.o.laststatus = 2
vim.o.cmdheight = 1
vim.o.showtabline = 2
local cur = setup_layout("hsplit")
winsep.setup(
  { pane_frame = true, pane_frame_mode = "always", pane_frame_edges = "screen", frame_corner = "meander" },
  require("loong.colors").get()
)
winsep.update()
local before_count = #floats()
t.eq(before_count, 4, "always 模式先画出四条边")
t.eq(vim.api.nvim_get_option_value("winbar", { win = cur }), "%#Normal# ", "always 模式先占好 winbar")

local float_buf = vim.api.nvim_create_buf(false, true)
local float_win = vim.api.nvim_open_win(float_buf, true, {
  relative = "editor",
  row = 2,
  col = 2,
  width = 20,
  height = 3,
  style = "minimal",
})
winsep.update()
t.eq(#floats(), before_count + 1, "浮窗聚焦时四条边仍在（只多出测试浮窗自己）")
t.eq(vim.api.nvim_get_option_value("winbar", { win = cur }), "%#Normal# ", "浮窗聚焦时 winbar 不被还回去")

vim.api.nvim_win_close(float_win, true)
vim.api.nvim_set_current_win(cur)
winsep.update()
t.eq(#floats(), before_count, "关掉浮窗后边框恢复正常")
t.eq(vim.api.nvim_get_option_value("winbar", { win = cur }), "%#Normal# ", "关掉浮窗后 winbar 仍占着")
winsep.clear()

-- ls=3 只有屏幕最底下那一条 statusline：非底部 pane 的底边落在窗间分隔行上，
-- 那一行是真行，不该像 ls=1/2 那样再退一行（退的是「本 pane 的 statusline 行」）。
vim.o.laststatus = 3
vim.o.cmdheight = 1
vim.o.showtabline = 2
vim.cmd("silent! only")
vim.cmd("split")
local top_win
for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
  if vim.api.nvim_win_get_config(w).relative == "" then
    if not top_win or vim.api.nvim_win_get_position(w)[1] < vim.api.nvim_win_get_position(top_win)[1] then
      top_win = w
    end
  end
end
vim.api.nvim_set_current_win(top_win)
setup_and_focus(top_win, {
  pane_frame = true,
  pane_frame_mode = "flash",
  pane_frame_edges = "screen",
  frame_corner = "meander",
})
local lowest
for _, f in ipairs(floats()) do
  if f.h == 1 and (not lowest or f.row > lowest.row) then
    lowest = f
  end
end
local tpos = vim.api.nvim_win_get_position(top_win)
local th = vim.api.nvim_win_get_height(top_win)
t.eq(lowest and lowest.row, tpos[1] + th, "ls=3 非底部 pane 的底边应画在窗间分隔行上，不后退")
winsep.clear()

-- always 模式 + 用户自定义 winbar：顶边下移避开用户 winbar，不永久盖住文件名且保持完整四条边
vim.o.laststatus = 3
vim.o.cmdheight = 1
vim.o.showtabline = 2
local wb_win = setup_layout("vsplit")
vim.api.nvim_set_option_value("winbar", "%f", { win = wb_win })
winsep.setup(
  { pane_frame = true, pane_frame_mode = "always", pane_frame_edges = "screen", frame_corner = "meander" },
  require("loong.colors").get()
)
winsep.update()
local wb_pos = vim.api.nvim_win_get_position(wb_win)
local wb_floats = floats()
t.eq(#wb_floats, 4, "自定义 winbar 下 always 模式仍应画完整 4 条边")
local wb_up
for _, f in ipairs(wb_floats) do
  if f.h == 1 and (not wb_up or f.row < wb_up.row) then
    wb_up = f
  end
end
t.eq(wb_up and wb_up.row, wb_pos[1] + 1, "自定义 winbar 下顶边应避开 winbar 行（落在 row+1）")
t.eq(vim.api.nvim_get_option_value("winbar", { win = wb_win }), "%f", "用户自定义 winbar 不应被覆写")
winsep.clear()
vim.api.nvim_set_option_value("winbar", "", { win = wb_win })

-- 多 tab 隔离：两个 tab 的边框使用各自独立的 scratch buffer，互不覆盖行数
vim.o.laststatus = 3
vim.o.cmdheight = 1
vim.o.showtabline = 2
local tab1_win = setup_layout("vsplit")
local tab1 = vim.api.nvim_get_current_tabpage()
winsep.setup(
  { pane_frame = true, pane_frame_mode = "always", pane_frame_edges = "screen", frame_corner = "meander" },
  require("loong.colors").get()
)
winsep.update()
local function tab_vert_buf(tab)
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
    local c = vim.api.nvim_win_get_config(w)
    if c.relative ~= "" and c.width == 1 and c.height > 1 then
      local b = vim.api.nvim_win_get_buf(w)
      return b, vim.api.nvim_buf_line_count(b)
    end
  end
  return nil, 0
end
local t1_buf, t1_lines = tab_vert_buf(tab1)
t.ok(t1_buf ~= nil and t1_lines > 5, "tab1 竖边 buffer 应已绘制")

vim.cmd("tabnew")
local tab2 = vim.api.nvim_get_current_tabpage()
vim.cmd("split")
winsep.update()
local t2_buf, t2_lines = tab_vert_buf(tab2)
t.ok(t2_buf ~= nil and t2_buf ~= t1_buf, "tab2 应使用独立于 tab1 的 scratch buffer")
t.ok(t2_lines ~= t1_lines, "tab2（上下分屏）与 tab1（左右分屏）竖边行数不同")
t.eq(vim.api.nvim_buf_line_count(t1_buf), t1_lines, "tab2 绘制后 tab1 的竖边 buffer 行数不得被覆盖")
-- winsep.clear() 只清当前 tab 的占位 winbar，不干扰其它 tab
local tab1_wb_before = vim.api.nvim_get_option_value("winbar", { win = tab1_win })
winsep.clear()
t.eq(
  vim.api.nvim_get_option_value("winbar", { win = tab1_win }),
  tab1_wb_before,
  "在 tab2 调用 clear() 不应清掉 tab1 的占位 winbar"
)

vim.cmd("tabclose")
vim.api.nvim_set_current_win(tab1_win)
winsep.update()
t.ok(not vim.api.nvim_buf_is_valid(t2_buf), "关闭 tab2 后其 scratch buffer 应被自动回收")
winsep.clear()

-- always -> flash 切换：常驻框与占位 winbar 必须立即收干净
vim.o.laststatus = 2
vim.o.cmdheight = 1
vim.o.showtabline = 2
local af_win = setup_layout("hsplit")
winsep.setup(
  { pane_frame = true, pane_frame_mode = "always", pane_frame_edges = "screen", frame_corner = "meander" },
  require("loong.colors").get()
)
winsep.update()
t.eq(#floats(), 4, "always 模式前置画出 4 条边")
t.eq(vim.api.nvim_get_option_value("winbar", { win = af_win }), "%#Normal# ", "always 模式前置占 winbar")
winsep.setup(
  { pane_frame = true, pane_frame_mode = "flash", pane_frame_edges = "screen", frame_corner = "meander" },
  require("loong.colors").get()
)
t.eq(#floats(), 0, "always -> flash 后常驻框应立即收掉")
t.eq(vim.api.nvim_get_option_value("winbar", { win = af_win }), "", "always -> flash 后占位 winbar 应立即还原")

-- flash 亮框期间改 frame_corner：当前亮着的框应立即重绘为新角
local af_other = other_real_win(af_win)
vim.api.nvim_set_current_win(af_other)
winsep.update()
t.eq(#floats(), 4, "切窗触发 flash 画出 4 条边")
winsep.setup(
  { pane_frame = true, pane_frame_mode = "flash", pane_frame_edges = "screen", frame_corner = "round" },
  require("loong.colors").get()
)
vim.wait(50)
local top_line = nil
for _, f in ipairs(floats()) do
  if f.h == 1 then
    local l = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(f.win), 0, 1, false)[1]
    if l and l:find("╭", 1, true) then
      top_line = l
    end
  end
end
t.ok(top_line ~= nil, "flash 亮框期间切 frame_corner = round 应立即重绘为圆角")
winsep.clear()

t.done("tests/frame.lua")
