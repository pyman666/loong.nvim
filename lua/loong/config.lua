-- loong.nvim 配置状态：setup 合并、读取、单项修改
local M = {}

M.defaults = {
  transparent = false, -- true: Normal bg = NONE
  border = "lattice", -- "lattice" | "gap" | "none"
  winborder = "rounded", -- 浮窗边框：none/single/double/rounded/solid/shadow
  italic_comments = true,
  bold_keywords = false,
  terminal_colors = true,
  dim_inactive = true, -- 非活动窗口背景压暗
  active_border = true, -- 活动 pane 边框用更亮的银朱（winhighlight 实现）
  pane_frame = true, -- 给聚焦 pane 画一圈圆角矩形（原生浮窗实现）
  variant = "default", -- "default" | "blade"
}

local config = vim.deepcopy(M.defaults)

--- 合并并保存配置，返回最终配置。
---@param opts? table
---@return table
function M.setup(opts)
  config = vim.tbl_deep_extend("force", vim.deepcopy(M.defaults), opts or {})
  return config
end

--- 取当前配置（引用，勿直接改，用 `set`）。
---@return table
function M.get()
  return config
end

--- 修改单个配置项。
---@param key string
---@param value any
function M.set(key, value)
  config[key] = value
end

return M
