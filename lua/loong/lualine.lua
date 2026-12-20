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
  v = "視", -- visual
  V = "視", -- visual line
  ["\22"] = "視", -- visual block（Ctrl-V）
  c = "令", -- command
  R = "替", -- replace
  t = "擇", -- terminal
}

--- lualine 组件：中国时辰（如「申時」），UTC+8，与系统时区无关。
--- 背景随当前点缀色（accent / 时辰）变化，文字保持默认前景色；印章仍按模式变色。
--- 用法 `lualine_z = { require("loong.lualine").clock() }`。
---@param opts? { offset?: integer, half?: boolean }
---@return table
function M.clock(opts)
  local fn = require("loong.clock").shichen(opts)
  return {
    fn,
    color = function()
      local ok, colors = pcall(require, "loong.colors")
      if not ok then
        return nil
      end
      local p = colors.get()
      return { fg = p.bg, bg = p.accent or p.red_bright, gui = "bold" }
    end,
    __loong_clock = true,
  }
end

--- 原始 mode → 印章字。`nvim_get_mode().mode` 会返回多字符组合：终端插入是 "t"、
--- 终端 normal 是 "nt"，操作符等待是 "no"/"nov"，可视块是 "\22s"，替换是 "Rc"/"Rv"。
--- 直接查表会漏成原始字母（如「nt」），所以先按模式族归一：`n` 开头的统一当
--- normal（和 lualine 把 nt 显示成 NORMAL 一致），其余取首字母再查一次表。
---@param mode string
---@return string
local function seal_of(mode)
  if SEAL[mode] then
    return SEAL[mode]
  end
  if mode:sub(1, 1) == "n" then
    return SEAL.n
  end
  return SEAL[mode:sub(1, 1)] or mode
end

-- 自己放的印章组件：闭包没法比地址（每次 setup 都是新函数），函数又是值类型、
-- 不能挂字段，所以用弱键表认领。`seal = false` 时靠它把印章换回 "mode"。
local seal_fns = setmetatable({}, { __mode = "k" })

--- lualine 组件：印章式 mode 段。用法 `lualine_a = { require("loong.lualine").mode_seal() }`。
---@return function
function M.mode_seal()
  local fn = function()
    local mode = vim.api.nvim_get_mode().mode
    return " " .. seal_of(mode) .. " "
  end
  seal_fns[fn] = true
  return fn
end

--- 是不是 loong 自己放的印章组件。
---@param comp any
---@return boolean
local function is_loong_seal(comp)
  return type(comp) == "function" and seal_fns[comp] == true
end

--- 给 lualine 的 opts 打上默认印章（纯函数，不调用 setup）。
--- 用于 lazy.nvim 的 `opts = function(_, opts) ... end`：直接 return 它即可。
--- `seal = false` 时原样返回；显式传了 sections.lualine_a（且不是默认的 `{ "mode" }`）
--- 就尊重你的配置，不强行覆盖。
---@param opts? table
---@return table
function M.with_seal(opts)
  opts = opts or {}
  if require("loong.config").get().seal == false then
    return opts
  end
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

--- LazyVim 默认的 lualine_z 时间是「时钟图标 + 空格 + HH:MM」
--- （`"\u{F43A} " .. os.date("%R")`，图标是 Nerd Font 私有区字符，占 3 字节）。
--- 闭包没法比地址（每次 setup 都是新函数），只能试跑一次、按输出形状认领：以
--- `HH:MM` 结尾、前缀不超过 4 字节（一个图标 + 空格）才替换成时辰；用户换成带
--- 长文本的时间（如「北京时间 14:30」）就不动。
--- 失效条件：LazyVim 以后改了这段的格式（换图标还认得出，改成别的形状就认不出），
--- 认不出时不替换（保留 LazyVim 的原时钟），不会误伤用户的组件。
---@param comp any
---@return boolean
local function is_lazyvim_clock(comp)
  if type(comp) ~= "function" then
    return false
  end
  local ok, out = pcall(comp)
  if not ok or type(out) ~= "string" or not out:match("%d%d:%d%d$") then
    return false
  end
  local prefix = out:gsub("%d%d:%d%d$", "")
  return #prefix <= 4
end

--- 识别旧版 loong 时辰组件（纯函数），用于升级成带 color 的新表。
--- 新版表带 `__loong_clock` 标记，不需要（也不该）每次 load 都替换一遍：
--- 替换会丢掉运行时的改动，也没必要多生成一个闭包。
---@param comp any
---@return boolean
local function is_loong_clock(comp)
  if type(comp) == "function" then
    local ok, out = pcall(comp)
    return ok and type(out) == "string" and out:match("[時初正]$") ~= nil
  end
  return false
end

-- 等 lualine 的补挂 autocmd：单独一个 augroup，apply 成功就整个注销。
-- 不注销的话 User LazyLoad 会常驻，之后每加载一个插件都白跑一次 apply()。
local WAIT_GROUP = "LoongLualineDefault"
local waiting = false

local function unwait()
  waiting = false
  pcall(vim.api.nvim_del_augroup_by_name, WAIT_GROUP)
end

--- loong 还是当前配色吗。retry 是 vim.schedule 的：从排队到真正执行之间
--- 可能已经切走了，那时就不能再往 lualine 里补印章 / 时辰。
local function loong_active()
  local name = tostring(vim.g.colors_name or "")
  return name == "loong" or name:match("^loong%-") ~= nil
end

---切走配色时撤掉等待 lualine 的 autocmd，避免 lualine 之后才加载时在别的主题下补印章/时辰。
function M.teardown()
  unwait()
end

---apply() 返回 true = lualine 已就绪（之后不必再试）；false = 还没加载，等事件再来。
---@param apply fun(): boolean
local function retry_until_ready(apply)
  if apply() then
    unwait()
    return
  end
  -- lualine 还没加载：等 VeryLazy / VimEnter 之后再补一次。
  if waiting then
    return
  end
  waiting = true
  local group = vim.api.nvim_create_augroup(WAIT_GROUP, { clear = true })
  local function retry()
    vim.schedule(function()
      if not loong_active() then
        unwait()
        return
      end
      if apply() then
        unwait()
      end
    end)
  end
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "VeryLazy",
    once = true,
    callback = retry,
  })
  vim.api.nvim_create_autocmd("VimEnter", {
    group = group,
    once = true,
    callback = retry,
  })
  -- loong 在 VeryLazy / VimEnter 之后才加载时上面两个事件已经过去；
  -- 补挂 LazyLoad，每次插件加载完再试一次（apply 只补空段，幂等）。
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "LazyLoad",
    callback = retry,
  })
end

--- 把印章（mode 段）和中国时辰（右侧时间）设为默认（loong 零配置开启）。
--- 只改「用户没显式配」的段：mode 段还是 "mode" 才换印章（想关掉用 `seal = false`，
--- 不是把 lualine_a 写成 "mode"——LazyVim 默认就是 "mode"，分不出来）；lualine_z 为空
--- 则补一个时辰、还是 LazyVim 的默认时钟（图标 + `HH:MM`）才替换。用户自己配过的段不动
--- （想去掉时辰，把 `sections.lualine_z` 设成别的或 `{}`）。lualine 若还没加载
--- （如 LazyVim 的 VeryLazy 事件），等它加载后再补。在 `require("loong").load()` 里自动调用。
function M.apply_default()
  local function apply()
    local ok, lualine = pcall(require, "lualine")
    if not ok then
      return false
    end
    local cfg = lualine.get_config()
    cfg.sections = cfg.sections or {}

    -- 印章：默认 mode 段；seal = false 时把之前放进去的印章换回 "mode"，
    -- 这样 `:Loong seal` 能立刻看到效果，而不是要重启 lualine。
    local a = cfg.sections.lualine_a
    if require("loong.config").get().seal ~= false then
      if a == nil or (#a == 1 and a[1] == "mode") then
        cfg.sections.lualine_a = { M.mode_seal() }
      end
    elseif a and #a == 1 and is_loong_seal(a[1]) then
      a[1] = "mode"
    end

    -- 时辰：替换 LazyVim 默认时间；升级旧版 loong 时辰组件；没有 z 段就补一个
    local z = cfg.sections.lualine_z
    if z == nil then
      cfg.sections.lualine_z = { M.clock() }
    elseif #z == 1 and (is_lazyvim_clock(z[1]) or is_loong_clock(z[1])) then
      z[1] = M.clock()
    end

    -- 无条件 setup：load() 开头有 `hi clear`，会把 lualine 自己生成的 lualine_a_normal
    -- 等组一起清掉；lualine 只在 ColorScheme 事件里重建它们，而 `:Loong` 的各种开关
    -- 走的是 load()（不触发 ColorScheme）。不重建的话状态栏整片失去颜色（印章 / 时辰
    -- 那一块变成黑底黑字）。setup 幂等，且 lualine 会先清自己的 augroup，不会叠加。
    local ok, err = pcall(lualine.setup, cfg)
    if not ok then
      vim.notify("loong: lualine.setup failed: " .. tostring(err), vim.log.levels.ERROR)
      return false
    end
    return true
  end
  retry_until_ready(apply)
end

return M
