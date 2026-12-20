-- loong.nvim 盘龙 logo（默认 logo）
-- 像素风盘龙 + 上下「漢」字，60 列。
-- 提供 snacks.dashboard / dashboard / alpha 用的 header helper。
-- 图案为 loong 自绘盘龙（原 nvim 配置硬编码版，收编进主题）。
-- 配色交给主题的 SnacksDashboardHeader（默认金），不硬编码颜色。
local M = {}

--- 盘龙 ASCII（多行字符串）。
M.art = table.concat({
  '============================================================',
  '',
  '+++++++++++++++++++++++++    漢    +++++++++++++++++++++++++',
  '++++++++++++++++++    +++++++++ ++++++    ++++++++++++++++++',
  '+++++++++++++++    +++++      ++++    ++++   +++++++++++++++',
  '+++++++++++++   ++++++  .   ++ ++  ++ ++++++   +++++++++++++',
  '++++++++++++   ++           +++ +++ +++++++++   ++++++++++++',
  '+++++++++++  ++++++++  +++++  +++++    ++++++++  +++++++++++',
  '++++++++++  +++++++  ++ ++++   +++ +++  ++++++++  ++++++++++',
  '+++++++++   +++++++++++ +    +   ++++++ + ++++++   +++++++++',
  '+++++++++  ++++++++++      +    +++++   ++  +   +  +++++++++',
  '+++++++++  + +++++       +        ++  ++ ++   + +  +++++++++',
  '+++++++++  +  +++        +        +  +++++   ++++  +++++++++',
  '+++++++++  +   +        ++++    +++           +++  +++++++++',
  '+++++++++   ++           ++++                +++   +++++++++',
  '++++++++++  +++                         ++++++++  ++++++++++',
  '+++++++++++  +++++                     +++  +++  +++++++++++',
  '++++++++++++   +++++                 ++++  ++   ++++++++++++',
  '+++++++++++++   +++++++    ++++        +++++   +++++++++++++',
  '+++++++++++++++    +       +++++++  ++++++   +++++++++++++++',
  '++++++++++++++++++    ++++++++++   +++     +++++++++++++++++',
  '+++++++++++++++++++++++++    漢    +++++++++++++++++++++++++',
  '',
  '============================================================'
}, "\n")

--- 返回盘龙 ASCII（多行字符串）。
---@return string
function M.header()
  return M.art
end

--- 给 snacks.dashboard 用的 header：整块套 SnacksDashboardHeader。
--- 在 dashboard 配置里：
---   section = { header = require("loong.logo").snacks() }
---@return string
function M.snacks()
  return M.art
end

--- 把盘龙设为 snacks dashboard 的默认 header（loong 默认开启）。
--- 仅当「没有 header」或「还是 LazyVim 的默认方块字 LAZYVIM logo」时替换；
--- 用户自己配过的 header（非方块字）不动。
--- 在 `require("loong").load()` 里自动调用。
---@return boolean true = snacks 已加载且看过 dashboard（之后不必再试）
local function apply()
  local ok, snacks = pcall(require, "snacks")
  if not ok or not snacks.config then
    return false
  end
  -- 注意用 `== nil` 区分 false：`dashboard = false` 是用户明确关掉启动页，
  -- 不能当成「没配」重建，也不能继续往下 index（false.preset 会直接报错）。
  local dashboard = snacks.config.dashboard
  if dashboard == nil then
    snacks.config.dashboard = { preset = { header = M.snacks() } }
    return true
  end
  if dashboard == false then
    return true
  end
  -- 只补 header，不重建整个 dashboard 表（否则会丢掉用户的其它 dashboard 字段）。
  -- preset = false 是用户明确关掉预设，和 dashboard = false 一样要尊重。
  if dashboard.preset == nil then
    dashboard.preset = {}
  elseif type(dashboard.preset) ~= "table" then
    return true
  end
  local h = dashboard.preset.header
  -- LazyVim 默认 logo 是 ██╗ 方块字；loong 的盘龙是 +/= 字符，不会误判。
  local is_lazyvim_default = type(h) == "string" and h:find("█") ~= nil
  if h == nil or is_lazyvim_default then
    dashboard.preset.header = M.snacks()
  end
  -- 用户自己配过 header：什么都别改，但也算「看过了」，别再挂等 snacks 的 autocmd。
  return true
end

-- 等 snacks 的补挂 autocmd：单独一个 augroup，apply 成功就整个注销。
-- 不注销的话 User LazyLoad 会常驻，之后每加载一个插件都白跑一次 apply()。
local WAIT_GROUP = "LoongLogoDefault"
local waiting = false

local function unwait()
  waiting = false
  pcall(vim.api.nvim_del_augroup_by_name, WAIT_GROUP)
end

--- loong 还是当前配色吗。retry 是 vim.schedule 的：从排队到真正执行之间
--- 可能已经切走了，那时就不能再往 snacks 里写 loong logo。
local function loong_active()
  local name = tostring(vim.g.colors_name or "")
  return name == "loong" or name:match("^loong%-") ~= nil
end

---切走配色时撤掉等待 snacks 的 autocmd，避免 snacks 之后才加载时在别的主题下补 loong logo。
function M.teardown()
  unwait()
end

function M.apply_default()
  if apply() then
    unwait()
    return
  end
  -- snacks 可能比配色加载得晚（dashboard 常是懒加载）：等它起来后再补一次。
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
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "VeryLazy", once = true, callback = retry })
  vim.api.nvim_create_autocmd("VimEnter", { group = group, once = true, callback = retry })
  -- 若 loong 本身在这两个事件之后才被加载（手动 require），而 snacks 又再往后懒加载，
  -- 上面两个事件就都错过了。补挂 LazyLoad：每次插件加载完再试一次（apply 幂等，不改用户配置）。
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "LazyLoad", callback = retry })
end

return M
