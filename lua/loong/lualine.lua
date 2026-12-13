-- loong.nvim lualine 主题构造器
-- 供 lua/lualine/themes/loong.lua 与 loong-blade.lua 复用。
local M = {}

local function bar(fg, bg, bold)
  return { fg = fg, bg = bg, gui = bold and "bold" or nil }
end

---@param p table loong palette
---@return table
function M.build(p)
  return {
    normal = {
      a = bar(p.bg, p.red_bright, true),
      b = bar(p.fg, p.surface),
      c = bar(p.muted, p.bg_alt),
    },
    insert = {
      a = bar(p.bg, p.green_bright, true),
      b = bar(p.fg, p.surface),
      c = bar(p.muted, p.bg_alt),
    },
    visual = {
      a = bar(p.bg, p.gold, true),
      b = bar(p.fg, p.surface),
      c = bar(p.muted, p.bg_alt),
    },
    replace = {
      a = bar(p.bg, p.red, true),
      b = bar(p.fg, p.surface),
      c = bar(p.muted, p.bg_alt),
    },
    command = {
      a = bar(p.bg, p.blue, true),
      b = bar(p.fg, p.surface),
      c = bar(p.muted, p.bg_alt),
    },
    terminal = {
      a = bar(p.bg, p.cyan, true),
      b = bar(p.fg, p.surface),
      c = bar(p.muted, p.bg_alt),
    },
    inactive = {
      a = bar(p.muted, p.bg_alt),
      b = bar(p.muted, p.bg_alt),
      c = bar(p.muted2, p.bg_alt),
    },
  }
end

-- 印章：把 mode 段做成一方朱印（红底 + 素字）。单字取「常/挿/视/择/令/替」。
-- 这些是状态栏字符串（lualine 会按显示宽度排版），不是 fillchars 那种 1 格槽位，
-- 全角字可以放；但换字形仍要实机看一遍有没有错位。
local SEAL = {
  n = "常", -- normal
  i = "挿", -- insert
  v = "视", -- visual
  V = "视", -- visual line
  ["\22"] = "视", -- visual block（Ctrl-V）
  c = "令", -- command
  R = "替", -- replace
  t = "择", -- terminal
}

--- lualine 组件：印章式 mode 段。用法 `lualine_a = { require("loong.lualine").mode_seal() }`。
---@return function
function M.mode_seal()
  return function()
    local mode = vim.api.nvim_get_mode().mode
    return " " .. (SEAL[mode] or mode) .. " "
  end
end

--- 给 lualine 的 opts 打上默认印章（纯函数，不调用 setup）。
--- 用于 lazy.nvim 的 `opts = function(_, opts) ... end`：直接 return 它即可。
--- 显式传了 sections.lualine_a（且第一项不是 "mode"）就尊重你的配置，不强行覆盖。
---@param opts? table
---@return table
function M.with_seal(opts)
  opts = opts or {}
  opts.sections = opts.sections or {}
  local a = opts.sections.lualine_a
  if a == nil then
    a = { M.mode_seal() }
  elseif #a == 1 and a[1] == "mode" then
    a[1] = M.mode_seal()
  end
  opts.sections.lualine_a = a
  return opts
end

--- 给 lualine 用的 setup 包装：印章默认开启。
--- 直接拿它替换 `require("lualine").setup(opts)` 即可。
---@param opts? table
function M.setup(opts)
  require("lualine").setup(M.with_seal(opts))
end

return M
