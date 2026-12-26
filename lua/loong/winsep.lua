-- loong.nvim pane 边框：给聚焦窗口画一圈矩形
-- 借鉴 colorful-winsep.nvim：用 nvim_open_win 开 relative="editor" 的透明浮窗，
-- 在 scratch buffer 里填 box-drawing 字符，围成矩形。原生实现，无外部依赖。
--
-- 默认 pane_frame_edges = "screen"：贴屏幕边缘也画，保证聚焦 pane 的框完整可见
-- （贴边那一侧会落在最外一圈 gutter / 内容上）。改成 "shared" 只画真实窗间
-- 分隔线、贴屏幕边不画，更克制但框可能不完整。
--
-- 显示模式 pane_frame_mode：
--   · "flash"（默认）：焦点换过去时亮约 2 秒，然后自动收掉。不占行、不动布局，
--     框短暂压住 pane 首/末行是看得见的代价，收掉后一个字都不挡。
--   · "always"：一直显示。顶边用 window-local `winbar` 在 pane 自己顶上占一行，
--     内容往下滚一行、不被边框压住；底边 Neovim 没有 winfooter、窗口高度又必须
--     铺满屏幕，只能收进 pane 自己的最后一行（不盖 statusline / 命令行，代价是
--     压住那行内容）。介意被压住就用默认的 flash。
--   · "off"：不画（等同 pane_frame = false）。
--
-- 竖边窗口是 width=1 height=h，buffer 需 h 行每行一个 │；横边是 height=1
-- width=w，buffer 单行 w 个 ─。行列方向别搞反，否则字符被窗口裁掉不显示。

local M = {}

local CORNERS = {
  round = { tl = "╭", tr = "╮", bl = "╰", br = "╯", h = "─", v = "│" },
  square = { tl = "┌", tr = "┐", bl = "└", br = "┘", h = "─", v = "│" },
  -- 回纹角：方正双线角 + 单线边，角才显眼（全双线会像两层矩形）
  meander = { tl = "╔", tr = "╗", bl = "╚", br = "╝", h = "─", v = "│" },
}
local EDGES = { "up", "down", "left", "right" }

-- flash 模式：框亮这么久之后自动收掉（毫秒）
local FLASH_MS = 2000

local state = {
  bufs = {}, -- tabpage -> { b1, b2, b3, b4 }，按 tab 隔离避免跨 tab 几何泄漏
  frames = {}, -- tabpage -> { up=winid, down=winid, left=winid, right=winid }
  text = {}, -- tabpage -> { edge = 上次写入的文本 }，避免重复 set_lines
  enabled = true,
  mode = "flash", -- "flash" | "always" | "off"
  palette = nil,
  edges = "shared", -- "shared" | "screen"
  corner = "meander",
  mine = {}, -- 自己开的浮窗 id：用来忽略自己引发的 WinClosed / WinNew
  creating = false, -- 正在开/收边框浮窗
  last_pane = nil, -- 上一次聚焦的真实 pane winid（flash 只在从其他 pane 切过来时触发）
}

local function current_real_win()
  local w = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_is_valid(w) and vim.api.nvim_win_get_config(w).relative == "" then
    return w
  end
  return nil
end

local function chars()
  return CORNERS[state.corner] or CORNERS.meander
end

-- 占行用的 winbar：一个空格，高亮跟着 Normal，边框浮窗会盖在这一行上。
-- 这个字符串同时也是占位标记：split 出来的新窗口会继承当前窗口的 winbar，
-- 所以不能只记住「我设过哪个窗口」，得按值把残留的占位扫掉。
local WINBAR_SPACER = "%#Normal# "

--- 扫掉指定 tab（或全部 tab）窗口上的占位 winbar；keep 那个窗口留着（本次要占行）。
---@param keep? integer
---@param only_tab? integer nil = 全部 tab
local function clear_winbar(keep, only_tab)
  local tabs = only_tab and { only_tab } or vim.api.nvim_list_tabpages()
  for _, tab in ipairs(tabs) do
    if vim.api.nvim_tabpage_is_valid(tab) then
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
        if
          win ~= keep
          and vim.api.nvim_win_get_config(win).relative == ""
          and vim.api.nvim_get_option_value("winbar", { win = win }) == WINBAR_SPACER
        then
          vim.api.nvim_set_option_value("winbar", "", { win = win })
        end
      end
    end
  end
end

--- 高亮组：theme 模式用 loong 点缀色；components 模式跟随当前 colorscheme
local function set_hl(palette)
  if palette and palette.border_active then
    vim.api.nvim_set_hl(0, "LoongPaneFrame", { fg = palette.border_active })
    return
  end
  local spec = require("loong.util").resolve_theme_fg()
  vim.api.nvim_set_hl(0, "LoongPaneFrame", spec)
end

--- 只更新 pane_frame 高亮（时辰换色或第三方配色切换时用）。
---@param palette? table
function M.set_hl(palette)
  set_hl(palette)
end

--- 取（或建）指定 tab 专属的 4 个 scratch buffer（避免跨 tab 共享导致瞬时几何泄漏）
local function ensure_bufs(tab)
  local list = state.bufs[tab]
  if list then
    local valid = true
    for i = 1, 4 do
      if not (list[i] and vim.api.nvim_buf_is_valid(list[i])) then
        valid = false
        break
      end
    end
    if valid then
      return list
    end
  end
  list = {}
  for i = 1, 4 do
    local b = vim.api.nvim_create_buf(false, true)
    vim.bo[b].buftype = "nofile"
    vim.bo[b].bufhidden = "hide"
    vim.bo[b].swapfile = false
    list[i] = b
  end
  state.bufs[tab] = list
  state.text[tab] = {}
  return list
end

--- 释放指定 tab 的 scratch buffers 与文本缓存
local function delete_tab_bufs(tab)
  local list = state.bufs[tab]
  if list then
    for _, b in ipairs(list) do
      if b and vim.api.nvim_buf_is_valid(b) then
        pcall(vim.api.nvim_buf_delete, b, { force = true })
      end
    end
    state.bufs[tab] = nil
  end
  state.text[tab] = nil
end

--- 把 winid 归位到 buf（同一 tab 内复用），返回 winid
local function show_win(buf, winid, row, col, width, height)
  local cfg = {
    relative = "editor",
    style = "minimal",
    border = "none",
    focusable = false,
    mouse = false, -- 不吞鼠标点击/滚轮，事件穿透到下层窗口
    zindex = 50, -- 要浮在所有普通窗口之上
    width = math.max(width, 1),
    height = math.max(height, 1),
    row = row,
    col = col,
  }
  local id
  if winid and vim.api.nvim_win_is_valid(winid) then
    vim.api.nvim_win_set_config(winid, cfg)
    id = winid
  else
    id = vim.api.nvim_open_win(buf, false, cfg)
  end
  state.mine[id] = true
  -- winhl 是 window option，不能用 config 表传，单独设
  vim.api.nvim_set_option_value(
    "winhighlight",
    "Normal:LoongPaneFrame,NormalFloat:LoongPaneFrame",
    { win = id }
  )
  return id
end

local function hide_win(winid)
  if winid and vim.api.nvim_win_is_valid(winid) then
    vim.api.nvim_win_hide(winid)
  end
end

--- 当前 tab 的真实窗口（排除浮窗）
local function real_wins()
  local wins = {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == "" then
      local pos = vim.api.nvim_win_get_position(win)
      wins[#wins + 1] = {
        win = win,
        row = pos[1],
        col = pos[2],
        h = vim.api.nvim_win_get_height(win),
        w = vim.api.nvim_win_get_width(win),
      }
    end
  end
  return wins
end

local function covers_rows(o, row, h)
  return o.row <= row and o.row + o.h >= row + h
end

local function covers_cols(o, col, w)
  return o.col <= col and o.col + o.w >= col + w
end

--- 只返回真实存在的窗间分隔线位置（不碰屏幕边缘）
local function shared_edges(row, col, h, w, wins, cur)
  local top, bottom, left, right
  for _, o in ipairs(wins) do
    if o.win ~= cur then
      if covers_cols(o, col, w) then
        if o.row + o.h == row - 1 then
          top = row - 1
        end
        if o.row == row + h + 1 then
          bottom = row + h
        end
      end
      if covers_rows(o, row, h) then
        if o.col + o.w == col - 1 then
          left = col - 1
        end
        if o.col == col + w + 1 then
          right = col + w
        end
      end
    end
  end
  return top, bottom, left, right
end

--- 贴屏幕边缘也画（观感完整，但可能压内容 / 被 statusline 挡住）
local function screen_edges(row, col, h, w)
  local top = math.max(row - 1, 0)
  local bottom = math.min(row + h, vim.o.lines - 1)
  local left = math.max(col - 1, 0)
  local right = math.min(col + w, vim.o.columns - 1)
  return top, bottom, left, right
end

--- 计算聚焦窗口四周的边，返回 { edge = {row, col, w, h, text} } 或 nil。
--- 调用前 M.update() 已确认当前焦点在真实窗口上，浮窗不会进入这里。
---@return table|nil lay
local function layout()
  local wins = real_wins()
  if #wins < 2 then
    return nil -- 只有一个真实窗口时不画（浮窗不算）
  end

  local curwin = vim.api.nvim_get_current_win()
  local cur
  for _, w in ipairs(wins) do
    if w.win == curwin then
      cur = w
      break
    end
  end
  if not cur then
    return nil
  end

  local row, col, h, w = cur.row, cur.col, cur.h, cur.w
  local top, bottom, left, right
  if state.edges == "screen" then
    top, bottom, left, right = screen_edges(row, col, h, w)
  else
    top, bottom, left, right = shared_edges(row, col, h, w, wins, curwin)
  end

  -- 横边不能画到 tabline / 状态栏 / 命令行上。顶边落到 tabline 行时，退到
  -- pane 自己的顶行；底边没有行可占（Neovim 无 winfooter），退到 pane 自己的
  -- 最后一行。always 模式再用 winbar 把顶边那一行腾出来，不压内容；flash 模式
  -- 框是短暂的，不占行（占行会让内容区随框来回跳）。
  local min_row = 0
  local showtabline = vim.o.showtabline
  if showtabline == 2 or (showtabline == 1 and #vim.api.nvim_list_tabpages() > 1) then
    min_row = 1
  end
  -- 最后一条「内容行」：命令行上面还有 statusline 时再退一行。
  -- ls=2 每个窗口都有自己的 statusline；ls=1 只在多窗口时有（实测上下、
  -- 左右分屏都一样，最底下那个窗口也会让出那一行）；ls=3 只有全局那一条，
  -- 所以只有贴屏幕底部的 pane 才退。
  -- 注意只数真实窗口：边框浮窗也会出现在 tabpage_list_wins 里，不能算进来。
  local multi = #wins > 1
  -- ls=3 只有屏幕最底下那一条 statusline：非底部 pane 的底边落在窗间分隔行上，
  -- 那一行是真行，不该退。ls=2（每个窗口一条）和 ls=1（多窗口时每个窗口一条）
  -- 则对每个 pane 都成立。
  local screen_bottom = vim.o.lines - vim.o.cmdheight - 1
  local bottom_pane = row + h >= screen_bottom
  local has_statusline = vim.o.laststatus == 2
    or (vim.o.laststatus == 1 and multi)
    or (vim.o.laststatus == 3 and bottom_pane)
  local per_window_statusline = vim.o.laststatus == 2 or (vim.o.laststatus == 1 and multi)
  local max_row = vim.o.lines - vim.o.cmdheight - 1 - (has_statusline and 1 or 0)
  local reserve = state.mode == "always"
  local need_winbar = false
  -- ls=1/2 时，上下相邻两窗之间那一行是「上面那个窗口的 statusline」，
  -- 不是分隔线。横边落到那一行会盖住状态栏文字，所以收回聚焦 pane 自己的
  -- 首/末内容行（always 模式再用 winbar 把顶边腾到真行上）。ls=3 那一行是
  -- 普通分隔行，照画不误。
  if per_window_statusline and top and top == row - 1 and row > min_row then
    top = row
    need_winbar = reserve
  end
  if has_statusline and bottom and bottom == row + h then
    bottom = row + h - 1
  end
  if top and top < min_row then
    top = row -- 落到 tabline 行上：退到 pane 自己的顶行
    need_winbar = reserve
  elseif top and top == row then
    need_winbar = reserve -- 没有 tabline：窗口顶行就是 pane 自己的顶行
  end
  if bottom and bottom > max_row then
    bottom = max_row -- 落到 statusline / 命令行行上：退到最后一个内容行
  end
  -- always 模式下若窗口已有用户自己的非空 winbar，不把顶边压在用户的 winbar 上：
  -- 只要下方有空间就把顶边下移一行，保留完整矩形的同时不遮住用户 winbar。
  if need_winbar and top and top == row then
    local cur_wb = vim.api.nvim_get_option_value("winbar", { win = curwin })
    if cur_wb ~= "" and cur_wb ~= WINBAR_SPACER then
      need_winbar = false
      if bottom and row + 1 < bottom then
        top = row + 1
      elseif not bottom and row + 1 <= max_row then
        top = row + 1
      end
    end
  end
  if top and top > max_row then
    top = nil
  end
  if not (top or bottom or left or right) then
    return nil
  end

  local out = {}
  local x1 = left or col
  local x2 = right or (col + w - 1)
  local span = x2 - x1 + 1
  if span < 1 then
    return nil
  end

  local c = chars()
  local function horiz(drow, lcorner, rcorner)
    if span == 1 then
      return { row = drow, col = x1, w = 1, h = 1, text = c.h }
    end
    local t = {}
    t[1] = left and lcorner or c.h
    for _ = 2, span - 1 do
      t[#t + 1] = c.h
    end
    t[#t + 1] = right and rcorner or c.h
    return { row = drow, col = x1, w = span, h = 1, text = table.concat(t) }
  end

  if top then
    out.up = horiz(top, c.tl, c.tr)
  end
  if bottom then
    out.down = horiz(bottom, c.bl, c.br)
  end

  -- 竖边填在两条横线之间（不含角，角由横线承担）
  local y1 = (top and top + 1) or row
  local y2 = (bottom and bottom - 1) or (row + h - 1)
  local vspan = y2 - y1 + 1
  if vspan >= 1 and (left or right) then
    local t = {}
    for _ = 1, vspan do
      t[#t + 1] = c.v
    end
    local text = table.concat(t, "\n")
    if left then
      out.left = { row = y1, col = left, w = 1, h = vspan, text = text }
    end
    if right then
      out.right = { row = y1, col = right, w = 1, h = vspan, text = text }
    end
  end

  if need_winbar and top then
    out.winbar = true
  end
  return out
end

--- 把 text 写进 buffer（按行）；同一 tab 内文本没变就跳过
local function fill_buf(tab, edge, buf, text)
  local cache = state.text[tab]
  if not cache then
    cache = {}
    state.text[tab] = cache
  end
  if cache[edge] == text then
    return
  end
  cache[edge] = text
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(text, "\n", { plain = true }))
end

local flash_timer -- flash 模式的计时器；全局一个，每次重画都重新计时

local function flash_stop()
  if flash_timer then
    flash_timer:stop()
  end
end

local function flash_close()
  if flash_timer then
    flash_timer:stop()
    if not flash_timer:is_closing() then
      flash_timer:close()
    end
    flash_timer = nil
  end
end

--- 清理已关闭 tab 的窗口与 buffer 句柄，避免长时间编辑后残留无效 tabpage 键。
local function prune_closed_tabs()
  for tab in pairs(state.frames) do
    if not vim.api.nvim_tabpage_is_valid(tab) then
      state.frames[tab] = nil
      delete_tab_bufs(tab)
    end
  end
  for tab in pairs(state.bufs) do
    if not vim.api.nvim_tabpage_is_valid(tab) then
      delete_tab_bufs(tab)
    end
  end
end

--- 按几何布局把四条边画到浮窗上（同步路径与完整绘制路径共用）。
local function draw_edges(tab, frame, lay)
  local bufs = ensure_bufs(tab)
  state.creating = true
  for i, edge in ipairs(EDGES) do
    local geo = lay[edge]
    if geo then
      fill_buf(tab, edge, bufs[i], geo.text)
      frame[edge] = show_win(bufs[i], frame[edge], geo.row, geo.col, geo.w, geo.h)
    else
      hide_win(frame[edge])
      frame[edge] = nil
    end
  end
  state.creating = false
end

--- flash 模式：画完等 FLASH_MS 自动收。到点只收浮窗，不动布局。
local function flash_start()
  if not flash_timer then
    flash_timer = assert(vim.uv.new_timer())
  end
  flash_timer:stop()
  flash_timer:start(
    FLASH_MS,
    0,
    vim.schedule_wrap(function()
      if state.enabled and state.mode == "flash" then
        M.clear_all()
      end
    end)
  )
end

--- 主入口：根据聚焦窗口重画边框
---@param opts? { flash?: boolean }
function M.update(opts)
  if not state.enabled then
    return
  end
  prune_closed_tabs()
  local force_flash = opts and opts.flash == true

  local curwin = current_real_win()
  if not curwin then
    -- 聚焦的是浮窗（which-key / LSP hover / picker / cmdline 等）：
    -- 不改 last_pane，也不拆框，等焦点回到真实 pane 再判断。
    return
  end

  local prev_pane = state.last_pane
  local switched_pane = (prev_pane ~= nil and prev_pane ~= curwin)
  state.last_pane = curwin

  local tab = vim.api.nvim_get_current_tabpage()
  local frame = state.frames[tab]

  -- flash 模式严格只在「从其他真实 pane 切到当前真实 pane」（或显式开关）时点亮；
  -- 其他时候（临时浮窗开关、窗口缩放、初始化等）绝不点亮。
  -- 若当前正处于 2 秒点亮期内发生缩放/关窗，仅同步位置（或单窗时收框），不重置计时器。
  if state.mode == "flash" and not switched_pane and not force_flash then
    if not frame then
      return
    end
    set_hl(state.palette)
    local lay = layout()
    if not lay then
      M.clear()
      return
    end
    draw_edges(tab, frame, lay)
    return
  end

  set_hl(state.palette)

  if not frame then
    frame = {}
    state.frames[tab] = frame
  end

  local lay = layout()
  if not lay then
    M.clear()
    return
  end

  -- always 模式顶边要占行时用 winbar 在 pane 顶上腾出一行；不占行就还原，别让内容区
  -- 一直少一行。窗口自己已有非空 winbar 时 layout() 已将顶边下移避开，不覆盖也不清空。
  -- 新 split 会继承上一个窗口的占位，那种情况本来就已经占好了行，直接沿用。
  local wb = vim.api.nvim_get_option_value("winbar", { win = curwin })
  local reserve = lay.winbar and (wb == "" or wb == WINBAR_SPACER)
  clear_winbar(reserve and curwin or nil, tab)
  if reserve then
    vim.api.nvim_set_option_value("winbar", WINBAR_SPACER, { win = curwin })
  end

  draw_edges(tab, frame, lay)

  -- flash：框跟着焦点亮一下就走；always：一直开着，不需要计时器。
  if state.mode == "flash" then
    flash_start()
  else
    flash_stop()
  end
end

--- 清掉当前 tab 的边框
function M.clear()
  flash_stop()
  local tab = vim.api.nvim_get_current_tabpage()
  local frame = state.frames[tab]
  if frame then
    for _, edge in ipairs(EDGES) do
      hide_win(frame[edge])
    end
    state.frames[tab] = nil
  end
  -- 先收边框再还 winbar：只清当前 tab，不干扰其它 tab 的占位 winbar。
  clear_winbar(nil, tab)
end

--- 清掉所有 tab 的边框
function M.clear_all()
  flash_stop()
  local tabs = {}
  for tab in pairs(state.frames) do
    tabs[#tabs + 1] = tab
  end
  for _, tab in ipairs(tabs) do
    local frame = state.frames[tab]
    for _, edge in ipairs(EDGES) do
      hide_win(frame[edge])
    end
    state.frames[tab] = nil
  end
  clear_winbar(nil)
end

--- 切到别的配色时收干净：边框浮窗、占位 winbar、autocmd 全部撤掉。
--- 只 clear_all 不够：LoongPaneFrame 还在的话，下一次 WinEnter 又会按 loong 的
--- 色板把框画回来。
function M.teardown()
  state.enabled = false
  state.palette = nil
  pcall(vim.api.nvim_del_augroup_by_name, "LoongPaneFrame")
  M.clear_all()
  flash_close()
  local tabs = {}
  for tab in pairs(state.bufs) do
    tabs[#tabs + 1] = tab
  end
  for _, tab in ipairs(tabs) do
    delete_tab_bufs(tab)
  end
  -- clear_all 之前就删了 autocmd，WinClosed 不会再把 mine 里的旧窗口 id 清掉。
  state.mine = {}
  state.text = {}
  state.last_pane = nil
end

--- 开关（`:Loong pane_frame` 用）。配置是 off 时重新打开回落到 flash。
function M.enable(v)
  if v and state.mode == "off" then
    state.mode = "flash"
  end
  state.enabled = v
  if not v then
    M.clear_all()
  else
    M.update({ flash = true })
  end
end

--- 生效显示模式：pane_frame = false 或 pane_frame_mode = "off" 都是 off。
---@param opts table
---@return string
local function mode_of(opts)
  local mode = opts.pane_frame_mode
  if mode ~= "always" and mode ~= "flash" then
    mode = "flash"
  end
  if opts.pane_frame == false or opts.pane_frame_mode == "off" then
    mode = "off"
  end
  return mode
end

--- 注册 autocmd（幂等）。layout 要等窗口停稳，统一 vim.schedule。
---@param opts? table
---@param palette? table nil = 跟随用户当前 colorscheme；table = 使用 loong 点缀色
function M.setup(opts, palette)
  opts = opts or {}
  local prev_mode = state.mode
  local next_edges = opts.pane_frame_edges == "screen" and "screen" or "shared"
  local edges_changed = state.edges ~= next_edges
  state.palette = palette
  state.edges = next_edges
  local corner = opts.frame_corner or "meander"
  if not CORNERS[corner] then
    corner = "meander"
  end
  local corner_changed = state.corner ~= corner
  state.corner = corner
  state.mode = mode_of(opts)
  state.enabled = state.mode ~= "off"
  if state.enabled then
    set_hl(state.palette)
  end

  local group = vim.api.nvim_create_augroup("LoongPaneFrame", { clear = true })
  if state.enabled then
    if corner_changed or edges_changed then
      state.text = {}
    end
    state.last_pane = current_real_win()
    vim.api.nvim_create_autocmd(
      { "WinEnter", "WinNew", "WinClosed", "WinResized", "VimResized", "TabEnter", "VimEnter" },
      {
        group = group,
        callback = function(args)
          -- 自己开/收边框浮窗也会发 WinNew / WinClosed：不忽略的话每次收框都触发
          -- 重画，flash 就永远灭不掉。
          if args.event == "WinClosed" then
            local id = tonumber(args.match)
            if id and state.mine[id] then
              state.mine[id] = nil
              return
            end
          elseif state.creating then
            return
          end
          vim.schedule(function()
            M.update()
          end)
        end,
      }
    )
    if state.mode == "always" then
      vim.schedule(function()
        M.update()
      end)
    elseif prev_mode == "always" then
      -- 从 always 切回 flash：立刻收掉常驻框与占位 winbar，恢复干净的按需闪现状态。
      M.clear_all()
    elseif corner_changed or edges_changed then
      -- flash 亮框期间改四角或边缘模式：若当前已有亮着的框，立即按新样式同步重绘。
      local tab = vim.api.nvim_get_current_tabpage()
      if state.frames[tab] then
        vim.schedule(function()
          M.update()
        end)
      end
    end
  else
    M.clear_all()
  end
end

return M
