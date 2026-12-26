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

-- 时辰组件是否使用 loong 点缀色：由上层组件协调器在 theme / components 切换时注入，
-- 避免反向 require 上层模块。
local use_loong_palette = false

--- lualine 组件：中国时辰（如「申時」），UTC+8，与系统时区无关。
--- theme 模式下背景随当前点缀色（accent / 时辰）变化；components 模式下返回 nil，
--- 跟随用户当前 lualine 主题的 lualine_z 配色。也可用 `opts.color = true|false` 显式覆盖。
--- 用法 `lualine_z = { require("loong.lualine").clock() }`。
---@param opts? { offset?: integer, half?: boolean, color?: boolean }
---@return table
function M.clock(opts)
  opts = opts or {}
  local fn = require("loong.clock").shichen(opts)
  return {
    fn,
    color = function()
      if opts.color == false then
        return nil
      end
      if opts.color ~= true and not use_loong_palette then
        return nil
      end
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

--- lualine 组件：印章式 mode 段。用法 `lualine_a = { require("loong.lualine").mode_seal() }`。
---@return function
function M.mode_seal()
  return function()
    local mode = vim.api.nvim_get_mode().mode
    return " " .. seal_of(mode) .. " "
  end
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

-- 仅记录由 apply_default 自动注入的印章函数（函数引用在 lualine.get_config() 的
-- deepcopy 后仍保持同一身份）。时辰组件是表，deepcopy 后表身份会变，因此直接在
-- 自动注入的时辰表上打 `__loong_auto_clock = true` 标记，与用户手写的 `M.clock()` 区分。
local auto_seals = setmetatable({}, { __mode = "k" })

-- 记录被 apply_default 自动替换/补加的 lualine_z 原始状态，用于精确还原。
local saved_clock = nil

-- 等 lualine 的补挂 autocmd：单独一个 augroup，apply 成功就整个注销。
-- generation 用于使已排进 vim.schedule 的旧 retry 在 teardown / 关闭后立即失效，
-- 无需反向依赖上层协调模块。
local WAIT_GROUP = "LoongLualineDefault"
local waiting = false
local generation = 0
local pending_apply = nil

local function unwait()
  waiting = false
  pending_apply = nil
  generation = generation + 1
  pcall(vim.api.nvim_del_augroup_by_name, WAIT_GROUP)
end

--- 还原仅由 apply_default 自动注入的时辰段（绝不触碰用户手动配置的 clock()）。
--- 按 `__loong_auto_clock` 标记识别而非表地址，兼容真实 lualine.get_config() 返回 deepcopy。
---@param cfg table lualine config
---@return boolean changed
local function restore_auto_clock(cfg)
  local z = cfg.sections and cfg.sections.lualine_z
  if not (z and #z == 1 and type(z[1]) == "table" and z[1].__loong_auto_clock == true and saved_clock) then
    return false
  end
  if saved_clock.replaced ~= nil then
    z[1] = saved_clock.replaced
  elseif saved_clock.added then
    cfg.sections.lualine_z = nil
  end
  saved_clock = nil
  return true
end

--- 在 lualine 已加载的情况下，还原由 apply_default 自动注入的印章与时辰（不触碰用户手动配置）。
local function restore_loaded()
  local lualine = package.loaded["lualine"]
  if not lualine or type(lualine.get_config) ~= "function" then
    return
  end
  local cfg = lualine.get_config()
  if not cfg or not cfg.sections then
    return
  end
  local changed = false
  local a = cfg.sections.lualine_a
  if a and #a == 1 and auto_seals[a[1]] then
    auto_seals[a[1]] = nil
    a[1] = "mode"
    changed = true
  end
  if restore_auto_clock(cfg) then
    changed = true
  end
  if changed and type(lualine.setup) == "function" then
    pcall(lualine.setup, cfg)
  end
end

--- 切走配色或停用组件时撤掉等待 lualine 的 autocmd，并还原由 apply_default 注入的段。
function M.teardown()
  use_loong_palette = false
  unwait()
  restore_loaded()
end

--- apply() 返回 true = lualine 已就绪（之后不必再试）；false = 还没加载，等事件再来。
---@param apply fun(): boolean
local function retry_until_ready(apply)
  if apply() then
    unwait()
    return
  end
  -- lualine 还没加载：更新最新的 apply 闭包，等 VeryLazy / VimEnter / LazyLoad 再试。
  pending_apply = apply
  if waiting then
    return
  end
  waiting = true
  local token = generation
  local group = vim.api.nvim_create_augroup(WAIT_GROUP, { clear = true })
  local function retry()
    vim.schedule(function()
      if not waiting or token ~= generation then
        return
      end
      local c = require("loong.config").get()
      if c.seal == false and c.clock == false then
        unwait()
        return
      end
      local fn = pending_apply
      if fn and fn() then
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
--- 只改「用户没显式配」的段：mode 段还是 "mode" 才换印章（想关掉用 `seal = false`）；
--- lualine_z 为空则补一个时辰、还是 LazyVim 的默认时钟（图标 + `HH:MM`）才替换（想关掉用
--- `clock = false`）。用户自己配过的段（含手动写入的 `require("loong.lualine").clock()` 与
--- `mode_seal()`）绝不覆盖或清空。
---@param opts? table
---@param with_loong_palette? boolean true/nil = 使用 loong 色板并在 hi clear 后重建高亮；false = 纯组件模式
function M.apply_default(opts, with_loong_palette)
  local prev_palette = use_loong_palette
  local palette_mode = with_loong_palette ~= false
  use_loong_palette = palette_mode
  local must_setup = palette_mode or (prev_palette ~= palette_mode)

  local function read_flags(use_live)
    local live = require("loong.config").get()
    if use_live or type(opts) ~= "table" then
      return live.seal ~= false, live.clock ~= false
    end
    local seal = opts.seal ~= nil and opts.seal or live.seal
    local clock = opts.clock ~= nil and opts.clock or live.clock
    return seal ~= false, clock ~= false
  end

  local function apply(use_live)
    local ok, lualine = pcall(require, "lualine")
    if not ok then
      return false
    end
    local want_seal, want_clock = read_flags(use_live)
    local cfg = lualine.get_config()
    cfg.sections = cfg.sections or {}
    local changed = false

    -- 印章：默认 mode 段；seal = false 时只把 apply_default 自动放进去的印章换回 "mode"，
    -- 绝不触碰用户手动配置的 mode_seal()。
    local a = cfg.sections.lualine_a
    if want_seal then
      if a == nil or (#a == 1 and a[1] == "mode") then
        local fn = M.mode_seal()
        auto_seals[fn] = true
        cfg.sections.lualine_a = { fn }
        changed = true
      end
    elseif a and #a == 1 and auto_seals[a[1]] then
      auto_seals[a[1]] = nil
      a[1] = "mode"
      changed = true
    end

    -- 时辰：clock = true 时替换 LazyVim 默认时间 / 升级旧版 / 补空 z 段；
    -- clock = false 时只还原 apply_default 自己放进去的时辰，绝不动用户手写配置。
    local z = cfg.sections.lualine_z
    if want_clock then
      if z == nil then
        local comp = M.clock()
        comp.__loong_auto_clock = true
        saved_clock = { added = true }
        cfg.sections.lualine_z = { comp }
        changed = true
      elseif #z == 1 and is_lazyvim_clock(z[1]) then
        local comp = M.clock()
        comp.__loong_auto_clock = true
        saved_clock = { replaced = z[1] }
        z[1] = comp
        changed = true
      elseif #z == 1 and is_loong_clock(z[1]) then
        local comp = M.clock()
        comp.__loong_auto_clock = true
        if not saved_clock then
          saved_clock = { added = true }
        end
        z[1] = comp
        changed = true
      end
    elseif restore_auto_clock(cfg) then
      changed = true
    end

    -- theme 模式下 load() 开头的 `hi clear` 会清掉 lualine_a_normal 等组，或刚切过
    -- palette 模式需要刷新时辰颜色，必须 setup 一次；纯组件模式下仅在段变化时 setup。
    if must_setup or changed then
      -- 标准 lualine 通过 dofile 加载主题文件；这里一并清掉 require 缓存，
      -- 兼容外部以 require("lualine.themes.loong*") 方式手动加载的场景。
      if palette_mode then
        package.loaded["lualine.themes.loong"] = nil
        package.loaded["lualine.themes.loong-blade"] = nil
        package.loaded["lualine.themes.loong-paper"] = nil
      end
      local setup_ok, err = pcall(lualine.setup, cfg)
      if not setup_ok then
        vim.notify("loong: lualine.setup failed: " .. tostring(err), vim.log.levels.ERROR)
        return false
      end
    end
    return true
  end

  local init_seal, init_clock = read_flags(false)
  if not init_seal and not init_clock then
    unwait()
    if package.loaded["lualine"] then
      apply(false)
    end
    return
  end
  -- 立即尝试时尊重显式传入的 opts；延迟 retry 时实时读取当前 config，避免期间开关改动丢失。
  if apply(false) then
    unwait()
    return
  end
  retry_until_ready(function()
    return apply(true)
  end)
end

return M
