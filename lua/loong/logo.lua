-- loong.nvim 盘龙 logo（默认 logo）
-- 提供启动页用的盘龙 ASCII 与一个 snacks.dashboard header helper。
-- 纯 ASCII，不依赖任何插件的多色 chunk API，确保稳定。
-- 用法：require("loong.logo").header() / .snacks()。

local M = {}

M.art = table.concat({
  "                    ,----,                     ",
  "          ,==.     /  \\  \\      ,==.           ",
  "         /    \\   |  _/   |    /    \\          ",
  "        |      \\  | / ,--'    /      |         ",
  "        |  ,--. \\ | |/  ,--. / ,--.  |         ",
  "        | |    \\ \\|    /    |/ /    | |        ",
  "   ,--. | |     \\     |      / /     | | ,--.  ",
  "  /    \\| |      |    |      | |      | |/    \\ ",
  " |      | '      '    '      ' '      ' |      |",
  " |      ,--------------------------------,      |",
  "  \\    /  \\  \\  \\  \\  \\  \\  \\  \\  \\  /  \\    / ",
  "   `--'    `--'`--'`--'`--'`--'`--'`--'    `--'  ",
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

return M
