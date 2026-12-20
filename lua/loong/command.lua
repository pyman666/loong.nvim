-- loong.nvim 命令：`:Loong` 运行时切换边框 / 透明 / 斜体等
local M = {}

local cfg = require("loong.config")

local function reload()
  -- 带上当前显示的变体；否则 `:colorscheme loong-paper` 后一按开关就弹回默认。
  require("loong").load({ variant = require("loong").active() })
end

local BORDER_VALUES = { "lattice", "meander", "ice", "gap", "none" }
local WINBORDER_VALUES = { "none", "single", "double", "rounded", "solid", "shadow" }
local FRAME_CORNER_VALUES = { "round", "square", "meander" }
local FRAME_MODE_VALUES = { "off", "always", "flash" }
local FRAME_EDGES_VALUES = { "screen", "shared" }
local ACCENT_VALUES = { "shichen", "cinnabar" }

--- 变体名从 definitions 读取，新增变体无需改命令。
local function variant_values()
  local out = {}
  for name in pairs(require("loong.variants").definitions) do
    out[#out + 1] = name
  end
  table.sort(out)
  return out
end

--- 补全：从候选里挑以 `arg` 开头的项
local function complete_list(values, arg)
  local out = {}
  for _, v in ipairs(values) do
    if v:sub(1, #arg) == arg then
      out[#out + 1] = v
    end
  end
  return out
end

--- 布尔翻转（按生效配置翻转，兼容变体默认值）
local function toggle(name, label)
  local cur = require("loong").opts()[name]
  cfg.set(name, not cur)
  reload()
  vim.notify(("loong: %s = %s"):format(label, tostring(not cur)), vim.log.levels.INFO)
end

--- 翻语法样式开关。styles{} 的显式字段优先于旧键（italic_comments / bold_keywords），
--- 所以写到「真正生效」的那一层：用户配过 styles.<group>.<field> 就改它，否则改旧键。
--- 只翻旧键的话，配了 styles 的机器上 `:Loong italic_comments` 会毫无反应。
---@param group string
---@param field string "italic" | "bold"
---@param legacy string 旧配置键
local function toggle_style(group, field, legacy)
  local cur = require("loong").opts()
  local styles = cur.styles or {}
  local s = styles[group]
  if type(s) == "table" and s[field] ~= nil then
    local next_styles = vim.deepcopy(styles)
    next_styles[group][field] = not s[field]
    cfg.set("styles", next_styles)
    reload()
    vim.notify(
      ("loong: styles.%s.%s = %s"):format(group, field, tostring(not s[field])),
      vim.log.levels.INFO
    )
    return
  end
  local value = not (cur[legacy] == true)
  cfg.set(legacy, value)
  reload()
  vim.notify(("loong: %s = %s"):format(legacy, tostring(value)), vim.log.levels.INFO)
end

--- 处理 `key=value` 形式的子命令
local handlers = {
  border = function(arg)
    if not vim.tbl_contains(BORDER_VALUES, arg) then
      vim.notify("loong: border 取值 lattice | meander | ice | gap | none", vim.log.levels.WARN)
      return
    end
    cfg.set("border", arg)
    reload()
  end,

  frame_corner = function(arg)
    if not vim.tbl_contains(FRAME_CORNER_VALUES, arg) then
      vim.notify("loong: frame_corner 取值 round | square | meander", vim.log.levels.WARN)
      return
    end
    cfg.set("frame_corner", arg)
    reload()
    vim.notify("loong: frame_corner = " .. arg, vim.log.levels.INFO)
  end,

  pane_frame_mode = function(arg)
    if not vim.tbl_contains(FRAME_MODE_VALUES, arg) then
      vim.notify("loong: pane_frame_mode 取值 off | always | flash", vim.log.levels.WARN)
      return
    end
    cfg.set("pane_frame_mode", arg)
    -- 模式自带「关」，和总开关联动，免得两处状态打架
    cfg.set("pane_frame", arg ~= "off")
    reload()
    vim.notify("loong: pane_frame_mode = " .. arg, vim.log.levels.INFO)
  end,

  winborder = function(arg)
    if not vim.tbl_contains(WINBORDER_VALUES, arg) then
      vim.notify("loong: winborder 取值 none/single/double/rounded/solid/shadow", vim.log.levels.WARN)
      return
    end
    cfg.set("winborder", arg)
    reload()
  end,

  pane_frame_edges = function(arg)
    if not vim.tbl_contains(FRAME_EDGES_VALUES, arg) then
      vim.notify("loong: pane_frame_edges 取值 screen | shared", vim.log.levels.WARN)
      return
    end
    cfg.set("pane_frame_edges", arg)
    reload()
    vim.notify("loong: pane_frame_edges = " .. arg, vim.log.levels.INFO)
  end,

  transparent = function()
    toggle("transparent", "transparent")
  end,

  dim_inactive = function()
    toggle("dim_inactive", "dim_inactive")
  end,

  pane_frame = function()
    local on = not cfg.get().pane_frame
    cfg.set("pane_frame", on)
    if on and cfg.get().pane_frame_mode == "off" then
      cfg.set("pane_frame_mode", "flash") -- 从 off 打开：回到默认的闪现
    end
    require("loong.winsep").enable(on)
    vim.notify(("loong: pane_frame = %s"):format(tostring(on)), vim.log.levels.INFO)
  end,

  active_border = function()
    toggle("active_border", "active_border")
  end,

  accent = function(arg)
    if not vim.tbl_contains(ACCENT_VALUES, arg) then
      vim.notify("loong: accent 取值 shichen | cinnabar", vim.log.levels.WARN)
      return
    end
    cfg.set("accent", arg)
    reload()
    vim.notify("loong: accent = " .. arg, vim.log.levels.INFO)
  end,

  italic_comments = function()
    toggle_style("comments", "italic", "italic_comments")
  end,

  bold_keywords = function()
    toggle_style("keywords", "bold", "bold_keywords")
  end,

  seal = function()
    local on = not (cfg.get().seal == true)
    cfg.set("seal", on)
    reload()
    vim.notify(("loong: seal = %s"):format(tostring(on)), vim.log.levels.INFO)
  end,

  terminal_colors = function()
    toggle("terminal_colors", "terminal_colors")
  end,

  variant = function(arg)
    local values = variant_values()
    if not vim.tbl_contains(values, arg) then
      vim.notify("loong: variant 取值 " .. table.concat(values, " | "), vim.log.levels.WARN)
      return
    end
    cfg.set("variant", arg)
    require("loong").load({ variant = arg })
    vim.notify("loong: variant = " .. arg, vim.log.levels.INFO)
  end,

  reload = function()
    reload()
    vim.notify("loong: reloaded", vim.log.levels.INFO)
  end,

  info = function()
    -- 用生效配置，体现变体默认值（如 blade 的 bold_keywords）
    local c = require("loong").opts()
    local lines = { "# loong config" }
    for _, k in ipairs({
      "variant", "accent", "border", "winborder", "transparent", "dim_inactive",
      "active_border", "pane_frame", "pane_frame_mode", "pane_frame_edges", "frame_corner",
      "italic_comments", "bold_keywords", "seal", "terminal_colors",
    }) do
      lines[#lines + 1] = ("%s = %s"):format(k, tostring(c[k]))
    end
    -- styles 是嵌套表，压成一行方便看；背景是运行时状态，不在 config 里。
    local styles = vim.inspect(c.styles or {}):gsub("%s+", " ")
    lines[#lines + 1] = "styles = " .. styles
    lines[#lines + 1] = "background = " .. vim.o.background
    vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "loong" })
  end,
}

--- 命令补全
function M.complete(_, arg)
  local head = arg:match("^(%S*)") or ""
  -- 只在输入第一个词时补全子命令
  if not arg:find("%s") then
    local subs = { "reload", "info" }
    for k in pairs(handlers) do
      if k ~= "reload" and k ~= "info" then
        subs[#subs + 1] = k
      end
    end
    table.sort(subs)
    return complete_list(subs, head)
  end
  -- `border <TAB>` / `winborder <TAB>` 补全取值
  local sub, val = arg:match("^(%S+)%s+(%S*)$")
  if sub == "border" then
    return complete_list(BORDER_VALUES, val or "")
  end
  if sub == "winborder" then
    return complete_list(WINBORDER_VALUES, val or "")
  end
  if sub == "variant" then
    return complete_list(variant_values(), val or "")
  end
  if sub == "accent" then
    return complete_list(ACCENT_VALUES, val or "")
  end
  if sub == "frame_corner" then
    return complete_list(FRAME_CORNER_VALUES, val or "")
  end
  if sub == "pane_frame_mode" then
    return complete_list(FRAME_MODE_VALUES, val or "")
  end
  if sub == "pane_frame_edges" then
    return complete_list(FRAME_EDGES_VALUES, val or "")
  end
  return {}
end

--- 执行 `:Loong {sub} [{arg}]`
function M.run(args)
  local sub, arg = args:match("^(%S+)%s*(.*)$")
  sub = sub or "info"
  arg = (arg and arg ~= "") and arg or nil

  local fn = handlers[sub]
  if not fn then
    vim.notify("loong: 未知子命令 " .. tostring(sub), vim.log.levels.WARN)
    return
  end
  fn(arg)
end

--- 注册 `:Loong` 命令（幂等）。exists 对用户命令返回 2，用 > 0 判断。
function M.setup()
  if vim.fn.exists(":Loong") > 0 then
    return
  end
  vim.api.nvim_create_user_command("Loong", function(o)
    M.run(o.args)
  end, {
    nargs = "*",
    desc = "loong.nvim runtime controls",
    complete = M.complete,
  })
end

return M
