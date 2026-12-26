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

  local config = require("loong.config")
  local cfg = config.get()
  local mode = config.normalize_mode(cfg.mode)
  h.info("模式: " .. mode)

  local name = tostring(vim.g.colors_name or "")
  if mode == "components" then
    h.info("纯组件模式，当前配色: " .. (name ~= "" and name or "(default)"))
  elseif require("loong.colorscheme").is_active() then
    h.ok("当前配色: " .. name)
  else
    h.info("loong 不是当前配色（colors_name = " .. name .. "）")
  end
  -- 显示中的变体可能与持久配置不同（用户改 'background' 时按背景自动切换），
  -- 所以报告实际生效的那个，并在不一致时把持久值也写出来。
  if config.uses_colorscheme(cfg) then
    local active_variant = require("loong").active()
    local variant_line = "变体: " .. tostring(active_variant or cfg.variant)
    local note = "background = " .. vim.o.background
    if active_variant and active_variant ~= cfg.variant then
      note = note .. "；config.variant = " .. tostring(cfg.variant) .. "，由 'background' 驱动"
    end
    h.info(variant_line .. "（" .. note .. "）")
  end

  -- 三个变体都检查：只测当前变体的话，blade / paper 的对比度从来没被验证过。
  local variants = require("loong.variants")
  for _, variant in ipairs({ "default", "blade", "paper" }) do
    local p = variants.resolve(variant)
    local tag = "[" .. variant .. "] "
    check_contrast(h, tag .. "正文 (Normal)", p.fg, p.bg, 12)
    check_contrast(h, tag .. "注释 (Comment)", p.muted, p.bg, 4.5)
    check_contrast(h, tag .. "行号 (LineNr)", p.muted, p.bg, 4.5)
    check_contrast(h, tag .. "关键字 (Keyword)", p.purple, p.bg, 4.5)
    check_contrast(h, tag .. "字符串 (String)", p.green, p.bg, 4.5)
    check_contrast(h, tag .. "类型 (Type)", p.blue, p.bg, 4.5)
    check_contrast(h, tag .. "错误 (DiagnosticError)", p.red, p.bg, 4.5)
  end

  -- 正在显示的那张色板再单独测一遍：上面三个是 variants.resolve() 的原始色板，
  -- 测不到 on_colors 改过的值（用户把注释调浅、正文调暗都只有这张表能反映）。
  local active_palette = require("loong").active_palette()
  if config.uses_colorscheme(cfg) and active_palette then
    local tag = "[active] "
    check_contrast(h, tag .. "正文 (Normal)", active_palette.fg, active_palette.bg, 12)
    check_contrast(h, tag .. "注释 (Comment)", active_palette.muted, active_palette.bg, 4.5)
    check_contrast(h, tag .. "行号 (LineNr)", active_palette.muted, active_palette.bg, 4.5)
    check_contrast(h, tag .. "关键字 (Keyword)", active_palette.purple, active_palette.bg, 4.5)
    check_contrast(h, tag .. "字符串 (String)", active_palette.green, active_palette.bg, 4.5)
    check_contrast(h, tag .. "类型 (Type)", active_palette.blue, active_palette.bg, 4.5)
    check_contrast(h, tag .. "错误 (DiagnosticError)", active_palette.red, active_palette.bg, 4.5)
  end

  if not config.uses_colorscheme(cfg) then
    h.info("纯组件模式，不由组件写入 terminal 16 色")
  elseif cfg.terminal_colors then
    if vim.g.terminal_color_0 and vim.g.terminal_color_15 then
      h.ok("terminal ANSI 16 色已写入")
    else
      h.warn("terminal_colors 开着但 terminal_color_* 未设置")
    end
  else
    h.info("terminal_colors 已关闭")
  end

  if not config.uses_components(cfg) then
    h.info("纯配色模式，UI 组件未启用")
  elseif cfg.pane_frame and cfg.pane_frame_mode ~= "off" then
    local frame = vim.api.nvim_get_hl(0, { name = "LoongPaneFrame", link = false })
    if frame.fg or frame.ctermfg then
      local src = require("loong.components").uses_loong_palette() and "loong 点缀色" or "当前配色"
      h.ok("pane_frame 高亮已定义（" .. src .. "）")
    else
      local raw = vim.api.nvim_get_hl(0, { name = "LoongPaneFrame" })
      if raw.link then
        h.info("pane_frame 链接到 " .. raw.link .. "（目标高亮未定义前景色）")
      else
        h.warn("pane_frame 开着但 LoongPaneFrame 高亮未定义")
      end
    end
  end
end

return M
