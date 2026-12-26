-- loong.nvim 命令：`:Loong` 运行时切换模式 / 边框 / 透明 / 斜体 / 组件等
local M = {}

local cfg = require("loong.config")

local function reload()
  require("loong").reload()
end

local MODE_VALUES = cfg.MODES
local BORDER_VALUES = cfg.BORDERS
local WINBORDER_VALUES = vim.list_extend(vim.deepcopy(cfg.WINBORDERS), { "false" })
local FRAME_CORNER_VALUES = cfg.FRAME_CORNERS
local FRAME_MODE_VALUES = cfg.FRAME_MODES
local FRAME_EDGES_VALUES = cfg.FRAME_EDGES
local ACCENT_VALUES = cfg.ACCENTS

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

--- 按所属层（colorscheme / components）执行重载或提示当前模式未启用该层。
---@param scope "colorscheme" | "components"
---@param label string
---@param val any
---@param action? fun()
---@param silent? boolean true = 激活状态下不弹常规 info 提示
local function apply_scoped(scope, label, val, action, silent)
  local active
  if scope == "colorscheme" then
    active = cfg.uses_colorscheme()
  else
    active = cfg.uses_components()
  end
  if not active then
    local cur_mode = cfg.normalize_mode(cfg.get().mode)
    local need = scope == "colorscheme" and "theme/colorscheme" or "theme/components"
    vim.notify(
      ("loong: %s = %s（当前为 %s 模式，切到 %s 生效）"):format(label, tostring(val), cur_mode, need),
      vim.log.levels.INFO
    )
    return
  end
  if action then
    action()
  else
    reload()
  end
  if not silent then
    vim.notify(("loong: %s = %s"):format(label, tostring(val)), vim.log.levels.INFO)
  end
end

--- 布尔翻转（按生效配置翻转，兼容变体默认值）
---@param name string
---@param label string
---@param scope "colorscheme" | "components"
local function toggle(name, label, scope)
  local cur = require("loong").opts()[name]
  local next_val = not cur
  cfg.set(name, next_val)
  apply_scoped(scope, label, next_val)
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
  local label, value
  if type(s) == "table" and s[field] ~= nil then
    local next_styles = vim.deepcopy(styles)
    value = not s[field]
    next_styles[group][field] = value
    cfg.set("styles", next_styles)
    label = ("styles.%s.%s"):format(group, field)
  else
    value = not (cur[legacy] == true)
    cfg.set(legacy, value)
    label = legacy
  end
  apply_scoped("colorscheme", label, value)
end

--- 处理 `key=value` 形式的子命令
local handlers = {
  mode = function(arg)
    if not vim.tbl_contains(MODE_VALUES, arg) then
      vim.notify("loong: mode 取值 " .. table.concat(MODE_VALUES, " | "), vim.log.levels.WARN)
      return
    end
    require("loong").set_mode(arg)
    vim.notify("loong: mode = " .. arg, vim.log.levels.INFO)
  end,

  border = function(arg)
    if not vim.tbl_contains(BORDER_VALUES, arg) then
      vim.notify("loong: border 取值 " .. table.concat(BORDER_VALUES, " | "), vim.log.levels.WARN)
      return
    end
    cfg.set("border", arg)
    apply_scoped("components", "border", arg, nil, true)
  end,

  frame_corner = function(arg)
    if not vim.tbl_contains(FRAME_CORNER_VALUES, arg) then
      vim.notify(
        "loong: frame_corner 取值 " .. table.concat(FRAME_CORNER_VALUES, " | "),
        vim.log.levels.WARN
      )
      return
    end
    cfg.set("frame_corner", arg)
    apply_scoped("components", "frame_corner", arg)
  end,

  pane_frame_mode = function(arg)
    if not vim.tbl_contains(FRAME_MODE_VALUES, arg) then
      vim.notify(
        "loong: pane_frame_mode 取值 " .. table.concat(FRAME_MODE_VALUES, " | "),
        vim.log.levels.WARN
      )
      return
    end
    cfg.set("pane_frame_mode", arg)
    -- 模式自带「关」，和总开关联动，免得两处状态打架
    cfg.set("pane_frame", arg ~= "off")
    apply_scoped("components", "pane_frame_mode", arg)
  end,

  winborder = function(arg)
    if not vim.tbl_contains(WINBORDER_VALUES, arg) then
      vim.notify(
        "loong: winborder 取值 " .. table.concat(WINBORDER_VALUES, "/"),
        vim.log.levels.WARN
      )
      return
    end
    local val = arg
    if arg == "false" then
      val = false
    end
    cfg.set("winborder", val)
    apply_scoped("components", "winborder", val, nil, true)
  end,

  pane_frame_edges = function(arg)
    if not vim.tbl_contains(FRAME_EDGES_VALUES, arg) then
      vim.notify(
        "loong: pane_frame_edges 取值 " .. table.concat(FRAME_EDGES_VALUES, " | "),
        vim.log.levels.WARN
      )
      return
    end
    cfg.set("pane_frame_edges", arg)
    apply_scoped("components", "pane_frame_edges", arg)
  end,

  transparent = function()
    toggle("transparent", "transparent", "colorscheme")
  end,

  dim_inactive = function()
    toggle("dim_inactive", "dim_inactive", "colorscheme")
  end,

  pane_frame = function()
    local on = not cfg.get().pane_frame
    cfg.set("pane_frame", on)
    if on and cfg.get().pane_frame_mode == "off" then
      cfg.set("pane_frame_mode", "flash") -- 从 off 打开：回到默认的闪现
    end
    apply_scoped("components", "pane_frame", on, function()
      require("loong.winsep").enable(on)
    end)
  end,

  active_border = function()
    toggle("active_border", "active_border", "components")
  end,

  accent = function(arg)
    if not vim.tbl_contains(ACCENT_VALUES, arg) then
      vim.notify("loong: accent 取值 " .. table.concat(ACCENT_VALUES, " | "), vim.log.levels.WARN)
      return
    end
    cfg.set("accent", arg)
    apply_scoped("colorscheme", "accent", arg)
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
    apply_scoped("components", "seal", on)
  end,

  clock = function()
    local on = not (cfg.get().clock ~= false)
    cfg.set("clock", on)
    apply_scoped("components", "clock", on)
  end,

  logo = function()
    local on = not (cfg.get().logo ~= false)
    cfg.set("logo", on)
    apply_scoped("components", "logo", on)
  end,

  terminal_colors = function()
    toggle("terminal_colors", "terminal_colors", "colorscheme")
  end,

  variant = function(arg)
    local values = variant_values()
    if not vim.tbl_contains(values, arg) then
      vim.notify("loong: variant 取值 " .. table.concat(values, " | "), vim.log.levels.WARN)
      return
    end
    cfg.set("variant", arg)
    apply_scoped("colorscheme", "variant", arg, function()
      require("loong").load({ variant = arg })
    end)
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
      "mode", "variant", "accent", "offset", "border", "winborder", "transparent", "dim_inactive",
      "active_border", "pane_frame", "pane_frame_mode", "pane_frame_edges", "frame_corner",
      "italic_comments", "bold_keywords", "seal", "clock", "logo", "terminal_colors",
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
  if sub == "mode" then
    return complete_list(MODE_VALUES, val or "")
  end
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
