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
function M.apply_default()
  local ok, snacks = pcall(require, "snacks")
  if not ok or not snacks.config then
    return
  end
  local preset = snacks.config.dashboard and snacks.config.dashboard.preset
  if not preset then
    snacks.config.dashboard = { preset = { header = M.snacks() } }
    return
  end
  local h = preset.header
  -- LazyVim 默认 logo 是 ██╗ 方块字；loong 的盘龙是 +/= 字符，不会误判。
  local is_lazyvim_default = type(h) == "string" and h:find("█") ~= nil
  if h == nil or is_lazyvim_default then
    preset.header = M.snacks()
  end
end

return M
