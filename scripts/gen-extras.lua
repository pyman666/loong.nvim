-- 从 palette 生成 extras（终端 / CLI 配色）。
-- 用法：nvim --headless --clean --cmd "set rtp+=." \
--         -c "luafile scripts/gen-extras.lua" -c qa
-- 色值只来自 lua/loong/palette.lua + variants.lua；不要手改生成物。
local variants = require("loong.variants")

local root = vim.fn.getcwd()

local function write(rel, text)
  local path = root .. "/" .. rel
  vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
  local f = assert(io.open(path, "w"))
  f:write(text)
  f:close()
  print("wrote " .. rel)
end

-- 变体 -> 文件名后缀 / 显示名
local styles = {
  { key = "default", file = "loong", name = "loong" },
  { key = "blade", file = "loong-blade", name = "loong-blade" },
  { key = "paper", file = "loong-paper", name = "loong-paper" },
}

-- Windows Terminal 的 16 色键顺序
local WT_KEYS = {
  "black", "red", "green", "yellow", "blue", "purple", "cyan", "white",
  "brightBlack", "brightRed", "brightGreen", "brightYellow",
  "brightBlue", "brightPurple", "brightCyan", "brightWhite",
}

local function windows_terminal(p, name)
  local t = p.terminal
  local lines = {
    "{",
    ('    "name": "%s",'):format(name),
    ('    "background": "%s",'):format(p.bg),
    ('    "foreground": "%s",'):format(p.fg),
    ('    "cursorColor": "%s",'):format(p.red_bright),
    ('    "selectionBackground": "%s",'):format(p.selection),
  }
  for i, key in ipairs(WT_KEYS) do
    local comma = i < #WT_KEYS and "," or ""
    lines[#lines + 1] = ('    "%s": "%s"%s'):format(key, t[i], comma)
  end
  lines[#lines + 1] = "}"
  return table.concat(lines, "\n") .. "\n"
end

local function wezterm(p, name)
  local t = p.terminal
  local ansi = {}
  local brights = {}
  for i = 1, 8 do
    ansi[i] = ('"%s"'):format(t[i])
  end
  for i = 9, 16 do
    brights[#brights + 1] = ('"%s"'):format(t[i])
  end
  return table.concat({
    "[colors]",
    ('background = "%s"'):format(p.bg),
    ('foreground = "%s"'):format(p.fg),
    ('cursor_bg = "%s"'):format(p.red_bright),
    ('cursor_fg = "%s"'):format(p.bg),
    ('selection_bg = "%s"'):format(p.selection),
    ('selection_fg = "%s"'):format(p.fg),
    ('ansi = [%s]'):format(table.concat(ansi, ", ")),
    ('brights = [%s]'):format(table.concat(brights, ", ")),
    "",
    "[metadata]",
    ('name = "%s"'):format(name),
    "",
  }, "\n")
end

for _, style in ipairs(styles) do
  local p = variants.resolve(style.key)
  write("extras/windows-terminal/" .. style.file .. ".json", windows_terminal(p, style.name))
  write("extras/wezterm/" .. style.file .. ".toml", wezterm(p, style.name))
end
