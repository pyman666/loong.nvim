-- loong.nvim pane 边框：给聚焦窗口画一圈完整的圆角矩形
-- 思路借鉴 colorful-winsep.nvim：用 nvim_open_win 开若干 relative="editor" 的
-- 透明浮窗（style=minimal / border=none / focusable=false / zindex 高于内容），
-- 在 scratch buffer 里填 box-drawing 字符，围成矩形。原生实现，无外部依赖。
-- 注意：竖边窗口是 width=1 height=h，buffer 需 h 行每行一个 │；横边是 height=1
-- width=w，buffer 单行 w 个 ─。行列方向别搞反，否则字符被窗口裁掉不显示。

local M = {}

local C = { tl = "╭", tr = "╮", bl = "╰", br = "╯", h = "─", v = "│" }
local EDGES = { "up", "down", "left", "right" }

local state = {
  bufs = nil, -- 4 个 scratch buffer，全局共享
  frames = {}, -- tabpage -> { up=winid, down=winid, left=winid, right=winid }
  enabled = true,
}

--- 高亮组：聚焦 pane 边框用银朱点睛
local function set_hl(palette)
  vim.api.nvim_set_hl(0, "LoongPaneFrame", { fg = palette.border_active })
end

--- 取（或建）4 个 scratch buffer
local function ensure_bufs()
  if state.bufs then
    return state.bufs
  end
  state.bufs = {}
  for i = 1, 4 do
    local b = vim.api.nvim_create_buf(false, true)
    vim.bo[b].buftype = "nofile"
    vim.bo[b].bufhidden = "hide"
    vim.bo[b].swapfile = false
    state.bufs[i] = b
  end
  return state.bufs
end

--- 把 winid 归位到 buf（同一 tab 内复用），返回 winid
local function show_win(buf, winid, row, col, width, height)
  local cfg = {
    relative = "editor",
    style = "minimal",
    border = "none",
    focusable = false,
    zindex = 50, -- 要浮在相邻窗口之上，否则左右竖边被内容盖住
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
  -- winhl 是 window option，不能用 config 表传，单独设
  vim.api.nvim_set_option_value("winhighlight",
    "Normal:LoongPaneFrame,NormalFloat:LoongPaneFrame", { win = id })
  return id
end

local function hide_win(winid)
  if winid and vim.api.nvim_win_is_valid(winid) then
    vim.api.nvim_win_hide(winid)
  end
end

--- 计算聚焦窗口四周四条边，返回 { edge = {row, col, w, h, lines} } 或 nil
local function layout()
  if vim.api.nvim_win_get_config(0).relative ~= "" then
    return nil -- 聚焦的是浮窗，不画
  end
  if #vim.api.nvim_tabpage_list_wins(0) < 2 then
    return nil -- 只有一个窗口时不画（屏幕边缘画框没意义）
  end

  local pos = vim.api.nvim_win_get_position(0)
  local row, col = pos[1], pos[2]
  local h, w = vim.fn.winheight(0), vim.fn.winwidth(0)
  local lines, columns = vim.o.lines, vim.o.columns

  -- 矩形四条边界线，各自 clamp 到屏幕内：贴屏幕边的 pane 边框内移，
  -- 保证矩形永远闭合（代价：贴边的 pane 边框会压住最外一圈内容/gutter）。
  local top = math.max(row - 1, 0)
  local bottom = math.min(row + h, lines - 1)
  local lefc = math.max(col - 1, 0)
  local rigc = math.min(col + w, columns - 1)
  if bottom - top < 2 or rigc - lefc < 2 then
    return nil -- 屏幕太小放不下边框
  end

  local out = {}

  -- 上/下横边：从 lefc 到 rigc，两端画圆角
  local function horiz(drow, lcorner, rcorner)
    local span = rigc - lefc + 1
    local text = lcorner .. C.h:rep(span - 2) .. rcorner
    return { row = drow, col = lefc, w = span, h = 1, text = text }
  end

  out.up = horiz(top, C.tl, C.tr)
  out.down = horiz(bottom, C.bl, C.br)

  -- 左 / 右竖边：填在两条横线之间（不含角，角由横线承担）。
  -- 浮窗 width=1 height=n，buffer 需 n 行每行一个 │（换行分隔）。
  local vspan = bottom - top - 1
  local vtext = {}
  for _ = 1, vspan do
    vtext[#vtext + 1] = C.v
  end
  local vbody = table.concat(vtext, "\n")
  out.left = { row = top + 1, col = lefc, w = 1, h = vspan, text = vbody }
  out.right = { row = top + 1, col = rigc, w = 1, h = vspan, text = vbody }
  return out
end

--- 把 text 写进 buffer（按行）
local function fill_buf(buf, text)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(text, "\n", { plain = true }))
end

--- 主入口：根据聚焦窗口重画边框
function M.update()
  if not state.enabled then
    return
  end
  local ok, palette = pcall(require, "loong.palette")
  if ok then
    set_hl(palette)
  end

  local tab = vim.api.nvim_get_current_tabpage()
  local frame = state.frames[tab]
  if not frame then
    frame = {}
    state.frames[tab] = frame
  end
  local bufs = ensure_bufs()

  local lay = layout()
  if not lay then
    M.clear()
    return
  end

  for i, edge in ipairs(EDGES) do
    local geo = lay[edge]
    if geo then
      fill_buf(bufs[i], geo.text)
      frame[edge] = show_win(bufs[i], frame[edge], geo.row, geo.col, geo.w, geo.h)
    else
      hide_win(frame[edge])
      frame[edge] = nil
    end
  end
end

--- 清掉当前 tab 的边框
function M.clear()
  local tab = vim.api.nvim_get_current_tabpage()
  local frame = state.frames[tab]
  if not frame then
    return
  end
  for _, edge in ipairs(EDGES) do
    hide_win(frame[edge])
  end
  state.frames[tab] = nil
end

--- 开关
function M.enable(v)
  state.enabled = v
  if not v then
    M.clear()
  else
    M.update()
  end
end

--- 注册 autocmd（幂等）。layout 要等窗口停稳，统一 vim.schedule。
function M.setup(opts)
  state.enabled = opts and opts.pane_frame ~= false
  local group = vim.api.nvim_create_augroup("LoongPaneFrame", { clear = true })
  vim.api.nvim_create_autocmd(
    { "WinEnter", "WinNew", "WinClosed", "WinResized", "VimResized", "TabEnter", "VimEnter" },
    {
      group = group,
      callback = function()
        vim.schedule(M.update)
      end,
    }
  )
  vim.schedule(M.update)
end

return M
