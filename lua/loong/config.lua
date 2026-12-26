-- loong.nvim 配置状态：setup 合并、校验、读取、单项修改
local M = {}

M.MODES = { "theme", "colorscheme", "components" }
M.BORDERS = { "lattice", "meander", "ice", "gap", "none" }
M.WINBORDERS = { "none", "single", "double", "rounded", "solid", "shadow" }
M.FRAME_CORNERS = { "round", "square", "meander" }
M.FRAME_MODES = { "off", "always", "flash" }
M.FRAME_EDGES = { "screen", "shared" }
M.ACCENTS = { "shichen", "cinnabar" }

M.defaults = {
  -- 运行模式：
  --   "theme"       （默认）colorscheme + 组件完整整体，组件颜色与 loong 色板/时辰联动
  --   "colorscheme" 纯配色，不改 fillchars / winborder / pane 框 / lualine 段 / dashboard logo
  --   "components"  纯组件，不覆盖当前 colorscheme，组件高亮跟随用户自己的配色
  mode = "theme",
  transparent = false, -- true: Normal bg = NONE
  border = "meander", -- "meander" | "lattice" | "ice" | "gap" | "none"
  winborder = "rounded", -- 浮窗边框：none/single/double/rounded/solid/shadow，或 false 不改
  italic_comments = true,
  bold_keywords = false,
  -- 语法样式表：{ comments, keywords, functions, variables } 各自 { italic, bold }
  -- 显式字段优先于上面的 italic_comments / bold_keywords。
  styles = {},
  -- 组件独立开关（mode = "theme" 或 "components" 时生效，均默认开启、显式配置可关）：
  -- 印章式 mode 段：lualine_a 还是 "mode" 时换成印章。
  -- 想保留经典 NORMAL/INSERT 就设 seal = false（LazyVim 默认也是 "mode"，
  -- 光看 lualine_a 分不出「默认」和「用户想关」，所以单列一个开关）。
  seal = true,
  clock = true, -- lualine 右侧中国时辰段
  logo = true, -- snacks.dashboard 玄龙默认 header
  offset = 8, -- 时辰与时辰点缀色共用的时区偏移（小时，默认 UTC+8 中国时间）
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

local ENUM_VALIDATORS = {
  mode = M.MODES,
  border = M.BORDERS,
  frame_corner = M.FRAME_CORNERS,
  pane_frame_mode = M.FRAME_MODES,
  pane_frame_edges = M.FRAME_EDGES,
  accent = M.ACCENTS,
}

-- 不在 defaults 里（无默认值）但允许传入 setup() 的公开钩子键
local EXTRA_KEYS = {
  on_colors = true,
  on_highlights = true,
}

local config = vim.deepcopy(M.defaults)

-- 记录用户显式设置过的键。变体的 opts 只作为「默认值」，
-- 不能覆盖用户（或 `:Loong ...`）显式设置的值。
local explicit = {}

--- 判断键名是否为公开配置项（防止拼错键如 transparant 静默写入死键）。
---@param key string
---@return boolean
local function is_known_key(key)
  return M.defaults[key] ~= nil or EXTRA_KEYS[key] == true
end

--- 归一化 mode：非法值回退为 "theme"。
---@param mode any
---@return "theme" | "colorscheme" | "components"
function M.normalize_mode(mode)
  if mode == "colorscheme" or mode == "components" or mode == "theme" then
    return mode
  end
  return "theme"
end

-- styles 允许的语法分组与样式属性
local STYLE_GROUPS = {
  comments = true,
  keywords = true,
  functions = true,
  variables = true,
}
local STYLE_FIELDS = {
  italic = true,
  bold = true,
}

--- 当前配置是否启用配色层。
---@param opts? table
---@return boolean
function M.uses_colorscheme(opts)
  local raw = (type(opts) == "table" and opts.mode ~= nil) and opts.mode or config.mode
  local mode = M.normalize_mode(raw)
  return mode == "theme" or mode == "colorscheme"
end

--- 当前配置是否启用组件层。
---@param opts? table
---@return boolean
function M.uses_components(opts)
  local raw = (type(opts) == "table" and opts.mode ~= nil) and opts.mode or config.mode
  local mode = M.normalize_mode(raw)
  return mode == "theme" or mode == "components"
end

--- 校验单个配置项；未知键或非法值发出警告并忽略，保留当前合法值，绝不覆盖已有配置。
---@param key string
---@param value any
---@return any normalized
---@return boolean valid
local function validate_field(key, value)
  if not is_known_key(key) then
    vim.notify(("loong: 未知配置项 %q，已忽略"):format(tostring(key)), vim.log.levels.WARN)
    return nil, false
  end

  local allowed = ENUM_VALIDATORS[key]
  if allowed then
    if vim.tbl_contains(allowed, value) then
      return value, true
    end
    vim.notify(
      ("loong: 未知 %s %q，已保持为 %s（可选 %s）"):format(
        key,
        tostring(value),
        tostring(config[key]),
        table.concat(allowed, " | ")
      ),
      vim.log.levels.WARN
    )
    return config[key], false
  end

  if key == "winborder" then
    if value == false or vim.tbl_contains(M.WINBORDERS, value) then
      return value, true
    end
    vim.notify(
      ("loong: 未知 winborder %q，已保持为 %s（可选 %s | false）"):format(
        tostring(value),
        tostring(config.winborder),
        table.concat(M.WINBORDERS, "/")
      ),
      vim.log.levels.WARN
    )
    return config.winborder, false
  end

  if key == "variant" then
    local defs = require("loong.variants").definitions
    if type(value) == "string" and defs[value] ~= nil then
      return value, true
    end
    local names = {}
    for k in pairs(defs) do
      names[#names + 1] = k
    end
    table.sort(names)
    vim.notify(
      ("loong: 未知 variant %q，已保持为 %s（可选 %s）"):format(
        tostring(value),
        tostring(config.variant),
        table.concat(names, " | ")
      ),
      vim.log.levels.WARN
    )
    return config.variant, false
  end

  if key == "offset" then
    if type(value) == "number" and value == value and math.abs(value) <= 24 then
      return value, true
    end
    vim.notify(
      ("loong: 无效 offset %q，已保持为 %s"):format(tostring(value), tostring(config.offset)),
      vim.log.levels.WARN
    )
    return config.offset, false
  end

  if type(M.defaults[key]) == "boolean" then
    if type(value) == "boolean" then
      return value, true
    end
    vim.notify(
      ("loong: %s 需要布尔值（收到 %s），已保持为 %s"):format(
        key,
        type(value),
        tostring(config[key])
      ),
      vim.log.levels.WARN
    )
    return config[key], false
  end

  if key == "styles" then
    if type(value) ~= "table" then
      vim.notify(
        ("loong: styles 需要表（收到 %s），已忽略"):format(type(value)),
        vim.log.levels.WARN
      )
      return config.styles, false
    end
    -- 空表显式清空已有样式覆盖
    if next(value) == nil then
      return {}, true
    end
    local out = {}
    local accepted = false
    for group, spec in pairs(value) do
      if not STYLE_GROUPS[group] then
        vim.notify(("loong: 未知 styles 分组 %q，已忽略"):format(tostring(group)), vim.log.levels.WARN)
      elseif type(spec) ~= "table" then
        vim.notify(
          ("loong: styles.%s 需要表（收到 %s），已忽略"):format(group, type(spec)),
          vim.log.levels.WARN
        )
      elseif next(spec) == nil then
        out[group] = {}
        accepted = true
      else
        local clean_spec = {}
        local group_ok = false
        for field, flag in pairs(spec) do
          if not STYLE_FIELDS[field] then
            vim.notify(
              ("loong: 未知 styles.%s.%s，已忽略（可选 italic | bold）"):format(group, tostring(field)),
              vim.log.levels.WARN
            )
          elseif type(flag) ~= "boolean" then
            vim.notify(
              ("loong: styles.%s.%s 需要布尔值（收到 %s），已忽略"):format(group, field, type(flag)),
              vim.log.levels.WARN
            )
          else
            clean_spec[field] = flag
            group_ok = true
          end
        end
        if group_ok then
          out[group] = clean_spec
          accepted = true
        end
      end
    end
    if not accepted then
      return config.styles, false
    end
    return out, true
  end

  if key == "on_colors" or key == "on_highlights" then
    if value == false or type(value) == "function" then
      return value, true
    end
    vim.notify(
      ("loong: %s 需要函数或 false（收到 %s），已忽略"):format(key, type(value)),
      vim.log.levels.WARN
    )
    return config[key], false
  end

  return value, true
end

--- 增量合并并保存配置，返回最终配置。可多次调用。
--- 未知键与非法值仅警告并忽略，不覆盖已有合法配置，也不污染 explicit 标记。
--- 传入 `styles = {}` 时清空已有样式覆盖，与 `config.set("styles", {})` 行为一致。
---@param opts? table
---@return table
function M.setup(opts)
  if type(opts) ~= "table" then
    return config
  end
  local clean = {}
  for key, value in pairs(opts) do
    local normalized, ok = validate_field(key, value)
    if ok then
      clean[key] = normalized
      explicit[key] = true
    end
  end
  if clean.styles ~= nil and next(clean.styles) == nil then
    config.styles = {}
    clean.styles = nil
  end
  if next(clean) ~= nil then
    config = vim.tbl_deep_extend("force", config, clean)
  end
  return config
end

--- 取当前配置（引用，勿直接改，用 `set`）。
---@return table
function M.get()
  return config
end

--- 修改单个配置项，并标记为用户显式设置（未知键或非法值忽略，不动原值）。
---@param key string
---@param value any
function M.set(key, value)
  local normalized, ok = validate_field(key, value)
  if ok then
    config[key] = normalized
    explicit[key] = true
  end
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
