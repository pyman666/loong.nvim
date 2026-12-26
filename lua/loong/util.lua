-- loong.nvim 颜色工具：hex / RGB / 亮度 / 对比度 / 混合
-- 只做纯计算，不依赖任何高亮状态；给 health、extras 生成、用户定制复用。
local M = {}

--- `#RRGGBB` -> r,g,b（0..255）
---@param hex string
---@return number, number, number
function M.hex_to_rgb(hex)
  hex = tostring(hex):gsub("^#", "")
  local r = tonumber(hex:sub(1, 2), 16) or 0
  local g = tonumber(hex:sub(3, 4), 16) or 0
  local b = tonumber(hex:sub(5, 6), 16) or 0
  return r, g, b
end

--- r,g,b（0..255）-> `#RRGGBB`
---@param r number
---@param g number
---@param b number
---@return string
function M.rgb_to_hex(r, g, b)
  local function clamp(x)
    return math.max(0, math.min(255, math.floor(x + 0.5)))
  end
  return ("#%02X%02X%02X"):format(clamp(r), clamp(g), clamp(b))
end

local function channel_lum(c)
  c = c / 255
  if c <= 0.03928 then
    return c / 12.92
  end
  return ((c + 0.055) / 1.055) ^ 2.4
end

--- WCAG 相对亮度（0..1）
---@param hex string
---@return number
function M.luminance(hex)
  local r, g, b = M.hex_to_rgb(hex)
  return 0.2126 * channel_lum(r) + 0.7152 * channel_lum(g) + 0.0722 * channel_lum(b)
end

--- WCAG 对比度，1..21
---@param fg string
---@param bg string
---@return number
function M.contrast(fg, bg)
  local a, b = M.luminance(fg), M.luminance(bg)
  if a < b then
    a, b = b, a
  end
  return (a + 0.05) / (b + 0.05)
end

--- 把 `fg` 以 `alpha`（0..1）叠到 `bg` 上，返回混合色
---@param fg string
---@param bg string
---@param alpha number
---@return string
function M.blend(fg, bg, alpha)
  local fr, fg_, fb = M.hex_to_rgb(fg)
  local br, bg_, bb = M.hex_to_rgb(bg)
  return M.rgb_to_hex(
    fr * alpha + br * (1 - alpha),
    fg_ * alpha + bg_ * (1 - alpha),
    fb * alpha + bb * (1 - alpha)
  )
end

--- 向白色插值 `amount`（0..1）
---@param hex string
---@param amount number
---@return string
function M.lighten(hex, amount)
  return M.blend("#FFFFFF", hex, amount)
end

--- 向黑色插值 `amount`（0..1）
---@param hex string
---@param amount number
---@return string
function M.darken(hex, amount)
  return M.blend("#000000", hex, amount)
end

--- 纯组件模式下聚焦框与活动分隔线共用的高亮探测顺序：
--- 优先边框/分隔线语义组（比正文安静），避免两处焦点提示取到不同色源。
M.THEME_BORDER_GROUPS = { "FloatBorder", "WinSeparator", "CursorLineNr", "Title", "Normal" }

--- 从当前 colorscheme 依次探测前景色（只取 fg/ctermfg，不带 bg，
--- 避免浮窗背景色把 1 格细框染成色带）。
---@param candidates? string[]
---@return table spec 可直接传给 nvim_set_hl 的高亮定义
function M.resolve_theme_fg(candidates)
  local list = candidates or M.THEME_BORDER_GROUPS
  for _, name in ipairs(list) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    if hl and (hl.fg ~= nil or hl.ctermfg ~= nil) then
      local spec = {}
      if hl.fg ~= nil then
        spec.fg = hl.fg
      end
      if hl.ctermfg ~= nil then
        spec.ctermfg = hl.ctermfg
      end
      return spec
    end
  end
  return { link = list[1] or "FloatBorder" }
end

return M
