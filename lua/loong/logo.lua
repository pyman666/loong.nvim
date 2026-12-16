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
local function apply()
  local ok, snacks = pcall(require, "snacks")
  if not ok or not snacks.config then
    return false
  end
  local dashboard = snacks.config.dashboard
  if not dashboard then
    snacks.config.dashboard = { preset = { header = M.snacks() } }
    return true
  end
  -- 只补 header，不重建整个 dashboard 表（否则会丢掉用户的其它 dashboard 字段）。
  dashboard.preset = dashboard.preset or {}
  local h = dashboard.preset.header
  -- LazyVim 默认 logo 是 ██╗ 方块字；loong 的盘龙是 +/= 字符，不会误判。
  local is_lazyvim_default = type(h) == "string" and h:find("█") ~= nil
  if h == nil or is_lazyvim_default then
    dashboard.preset.header = M.snacks()
    return true
  end
  return false
end

function M.apply_default()
  if apply() then
    return
  end
  -- snacks 可能比配色加载得晚（dashboard 常是懒加载）：等它起来后再补一次。
  -- 只在第一次调用时挂，避免每次 `:Loong` 重载都多注册一组 autocmd。
  if M._pending then
    return
  end
  M._pending = true
  local function retry()
    M._pending = false
    vim.schedule(apply)
  end
  vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = retry })
  vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = retry })
  -- 若 loong 本身在这两个事件之后才被加载（手动 require），而 snacks 又再往后懒加载，
  -- 上面两个事件就都错过了。补挂 LazyLoad：每次插件加载完再试一次（apply 幂等，不改用户配置）。
  vim.api.nvim_create_autocmd("User", { pattern = "LazyLoad", callback = retry })
end

return M
