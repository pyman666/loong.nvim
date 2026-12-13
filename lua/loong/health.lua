-- loong.nvim `:checkhealth loong`
local M = {}

local function health()
  return vim.health or require("vim.health")
end

--- 断言一组前景/背景对比度
---@param h table health 模块
---@param label string
---@param fg string
---@param bg string
---@param minimum number
local function check_contrast(h, label, fg, bg, minimum)
  local ratio = require("loong.util").contrast(fg, bg)
  local msg = ("%s 对背景 %.2f:1（要求 ≥ %.1f）"):format(label, ratio, minimum)
  if ratio + 0.005 >= minimum then
    h.ok(msg)
  else
    h.warn(msg)
  end
end

function M.check()
  local h = health()
  h.start("loong.nvim")

  if vim.fn.has("nvim-0.12") == 1 then
    h.ok("Neovim ≥ 0.12")
  else
    h.warn("需要 Neovim 0.12+（fillchars 拐角 / winborder）")
  end

  if vim.o.termguicolors then
    h.ok("'termguicolors' 已开启")
  else
    h.warn("'termguicolors' 未开启，颜色可能不准")
  end

  local cfg = require("loong.config").get()
  local name = tostring(vim.g.colors_name or "")
  if name == "loong" or name:match("^loong%-") then
    h.ok("当前配色: " .. name)
  else
    h.info("loong 不是当前配色（colors_name = " .. name .. "）")
  end
  h.info("变体: " .. tostring(cfg.variant))

  local p = require("loong.colors").get()
  check_contrast(h, "正文 (Normal)", p.fg, p.bg, 12)
  check_contrast(h, "注释 (Comment)", p.muted, p.bg, 4.5)
  check_contrast(h, "关键字 (Keyword)", p.purple, p.bg, 4.5)
  check_contrast(h, "字符串 (String)", p.green, p.bg, 4.5)
  check_contrast(h, "类型 (Type)", p.blue, p.bg, 4.5)
  check_contrast(h, "错误 (DiagnosticError)", p.red, p.bg, 4.5)

  if cfg.terminal_colors then
    if vim.g.terminal_color_0 and vim.g.terminal_color_15 then
      h.ok("terminal ANSI 16 色已写入")
    else
      h.warn("terminal_colors 开着但 terminal_color_* 未设置")
    end
  else
    h.info("terminal_colors 已关闭")
  end

  if cfg.pane_frame then
    local frame = vim.api.nvim_get_hl(0, { name = "LoongPaneFrame" })
    if frame.fg then
      h.ok("pane_frame 高亮已定义")
    else
      h.warn("pane_frame 开着但 LoongPaneFrame 高亮未定义")
    end
  end
end

return M
