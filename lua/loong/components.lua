-- loong.nvim 组件层：统一管理 borders / pane_frame / seal / clock / logo。
-- 通过注入 palette 与配色层解耦：
--   · palette ~= nil（mode = "theme"）：组件使用 loong 的色板与时辰点缀色；
--   · palette == nil（mode = "components"）：组件不覆盖用户配色，高亮跟随当前 colorscheme。
local M = {}

local active = false
local bound_palette = nil
local bound_opts = nil
-- 纯组件模式下 ColorSchemePre 已临时还原边框，等待 ColorScheme 后按新配色重套用。
local reapply_pending = false

local STANDALONE_GROUP = "LoongComponentsColorscheme"

--- 组件层当前是否处于激活状态。
---@return boolean
function M.is_active()
  return active
end

--- 当前组件是否绑定了 loong 自己的色板（只有 mode = "theme" 完整整体时为 true）。
---@return boolean
function M.uses_loong_palette()
  return active and bound_palette ~= nil
end

--- 纯组件模式下按当前 colorscheme 重建边框（fillchars / winborder / LoongWinSepActive）
--- 与聚焦框（LoongPaneFrame）高亮。
local function reapply_standalone()
  if not active or bound_palette ~= nil then
    return
  end
  local opts = bound_opts or require("loong.config").get()
  require("loong.borders").apply(opts, nil)
  require("loong.winsep").set_hl(nil)
end

--- 纯组件模式下监听 ColorSchemePre / ColorScheme：
---   · ColorSchemePre：先还原边框基准，避免把 loong 改过的 fillchars/winborder 污染给新配色；
---   · ColorScheme：捕获新配色的 fillchars/winborder 作为还原基准，再重新应用组件边框与高亮；
---   · 若 `:colorscheme` 失败（只发了 Pre），schedule 兜底把组件边框补回来。
local function watch_standalone_colorscheme()
  local group = vim.api.nvim_create_augroup(STANDALONE_GROUP, { clear = true })
  vim.api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    callback = function()
      if not active or bound_palette ~= nil then
        return
      end
      reapply_pending = true
      pcall(require("loong.borders").restore)
      vim.schedule(function()
        if not reapply_pending then
          return
        end
        reapply_pending = false
        reapply_standalone()
      end)
    end,
  })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      if not active or bound_palette ~= nil then
        reapply_pending = false
        return
      end
      if not reapply_pending then
        -- 已经在本次 colorscheme 加载期间（例如 :colorscheme loong）执行过 M.apply()
        return
      end
      reapply_pending = false
      reapply_standalone()
    end,
  })
end

local function unwatch_standalone_colorscheme()
  reapply_pending = false
  pcall(vim.api.nvim_del_augroup_by_name, STANDALONE_GROUP)
end

--- theme 模式下时辰跨档：只刷新组件的点缀色高亮。
---@param palette table
---@param opts? table
function M.refresh_accent(palette, opts)
  if not active or not bound_palette then
    return
  end
  bound_palette = palette
  bound_opts = opts or bound_opts
  require("loong.borders").set_active(palette, bound_opts)
  require("loong.winsep").set_hl(palette)
end

--- 应用组件层。
---@param opts? table 配置表
---@param palette? table nil = 跟随用户当前 colorscheme；table = 使用 loong 色板
function M.apply(opts, palette)
  opts = opts or require("loong.config").get()
  active = true
  bound_palette = palette
  bound_opts = opts
  reapply_pending = false

  require("loong.borders").apply(opts, palette)
  require("loong.winsep").setup(opts, palette)

  if palette == nil then
    watch_standalone_colorscheme()
  else
    unwatch_standalone_colorscheme()
  end

  local ok_logo, err_logo = pcall(require("loong.logo").apply_default, opts)
  if not ok_logo then
    vim.notify("loong: logo 应用失败: " .. tostring(err_logo), vim.log.levels.ERROR)
  end
  local ok_ll, err_ll = pcall(require("loong.lualine").apply_default, opts, palette ~= nil)
  if not ok_ll then
    vim.notify("loong: lualine 应用失败: " .. tostring(err_ll), vim.log.levels.ERROR)
  end
end

--- 彻底收掉所有组件：浮窗框、占位 winbar、fillchars、winborder、winhighlight、
--- dashboard logo、lualine 印章/时辰与等待事件。
function M.teardown()
  active = false
  bound_palette = nil
  bound_opts = nil
  unwatch_standalone_colorscheme()
  pcall(require("loong.winsep").teardown)
  pcall(require("loong.borders").restore)
  pcall(require("loong.logo").teardown)
  pcall(require("loong.lualine").teardown)
end

return M
