-- loong.nvim 配置状态：setup 合并、读取、单项修改
local M = {}

M.defaults = {
  transparent = false, -- true: Normal bg = NONE
  border = "meander", -- "meander" | "lattice" | "ice" | "gap" | "none"
  winborder = "rounded", -- 浮窗边框：none/single/double/rounded/solid/shadow
  italic_comments = true,
  bold_keywords = false,
  -- 语法样式表：{ comments, keywords, functions, variables } 各自 { italic, bold }
  -- 显式字段优先于上面的 italic_comments / bold_keywords。
  styles = {},
  -- 印章式 mode 段（默认开）：lualine_a 还是 "mode" 时换成印章。
  -- 想保留经典 NORMAL/INSERT 就设 seal = false（LazyVim 默认也是 "mode"，
  -- 光看 lualine_a 分不出「默认」和「用户想关」，所以单列一个开关）。
  seal = true,
  terminal_colors = true,
  dim_inactive = true, -- 非活动窗口背景压暗
  active_border = false, -- 活动 pane 分隔线改用点缀色（winhighlight 实现，默认关；开启后只有聚焦窗左上两侧的分隔线会变色）
  pane_frame = true, -- 沿聚焦 pane 画框（原生浮窗实现）
  pane_frame_mode = "flash", -- 显示模式：flash（亮约 2 秒后收，默认）| always（一直开）| off（不画）
  pane_frame_edges = "screen", -- "screen"（贴屏幕边也画，默认，保证框可见）| "shared"（只画窗间分隔线）
  frame_corner = "meander", -- 四角：meander（╔╗╚╝，默认）| square（┌┐└┘）| round（╭╮╰╯）
  accent = "shichen", -- 点缀色来源：shichen（随时辰，默认）| cinnabar（固定银朱）
  variant = "default", -- "default" | "blade" | "paper"
}

local config = vim.deepcopy(M.defaults)

-- 记录用户显式设置过的键。变体的 opts 只作为「默认值」，
-- 不能覆盖用户（或 `:Loong ...`）显式设置的值。
local explicit = {}

--- 增量合并并保存配置，返回最终配置。可多次调用。
---@param opts? table
---@return table
function M.setup(opts)
  opts = opts or {}
  config = vim.tbl_deep_extend("force", config, opts)
  for key in pairs(opts) do
    explicit[key] = true
  end
  return config
end

--- 取当前配置（引用，勿直接改，用 `set`）。
---@return table
function M.get()
  return config
end

--- 修改单个配置项，并标记为用户显式设置。
---@param key string
---@param value any
function M.set(key, value)
  config[key] = value
  explicit[key] = true
end

--- 某个键是否由用户显式设置过（变体默认值不应覆盖它）。
---@param key string
---@return boolean
function M.is_explicit(key)
  return explicit[key] == true
end

--- 恢复默认配置（主要用于测试 / 重新 setup）。
function M.reset()
  config = vim.deepcopy(M.defaults)
  explicit = {}
end

return M
