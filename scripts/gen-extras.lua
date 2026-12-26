-- 从 palette 生成 extras（终端 / CLI 配色）。
-- 用法：nvim --headless --clean --cmd "set rtp+=." \
--         -c "luafile scripts/gen-extras.lua" -c qa
-- 色值只来自 lua/loong/palette.lua + variants.lua；不要手改生成物。
local variants = require("loong.variants")

-- 以脚本自身位置定位仓库根目录，避免从其他目录执行时把 extras 写错位置。
local src = debug.getinfo(1, "S").source or ""
local script_path = src:sub(1, 1) == "@" and src:sub(2) or nil
local root = script_path and vim.fn.fnamemodify(script_path, ":p:h:h") or vim.fn.getcwd()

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

-- Ghostty 主题
local function ghostty(p, name)
  local t = p.terminal
  local lines = {
    ("# %s（generated from lua/loong/palette.lua）"):format(name),
    ('background = %s'):format(p.bg),
    ('foreground = %s'):format(p.fg),
    ('cursor-color = %s'):format(p.red_bright),
    ('cursor-text = %s'):format(p.bg),
    ('selection-background = %s'):format(p.selection),
    ('selection-foreground = %s'):format(p.fg),
  }
  for i = 1, 16 do
    lines[#lines + 1] = ("palette = %d=%s"):format(i - 1, t[i])
  end
  return table.concat(lines, "\n") .. "\n"
end

-- Alacritty
local function alacritty(p, name)
  local t = p.terminal
  local lines = {
    ("# %s（generated from lua/loong/palette.lua）"):format(name),
    "colors:",
    "  primary:",
    ("    background: '%s'"):format(p.bg),
    ("    foreground: '%s'"):format(p.fg),
    "  cursor:",
    ("    text: '%s'"):format(p.bg),
    ("    cursor: '%s'"):format(p.red_bright),
    "  selection:",
    ("    text: '%s'"):format(p.fg),
    ("    background: '%s'"):format(p.selection),
    "  normal:",
  }
  local names = { "black", "red", "green", "yellow", "blue", "magenta", "cyan", "white" }
  for i, key in ipairs(names) do
    lines[#lines + 1] = ("    %s: '%s'"):format(key, t[i])
  end
  lines[#lines + 1] = "  bright:"
  for i, key in ipairs(names) do
    lines[#lines + 1] = ("    %s: '%s'"):format(key, t[i + 8])
  end
  return table.concat(lines, "\n") .. "\n"
end

-- tmux：配色片段，source 即可（不覆盖 status-left/right 内容）
local function tmux(p, name)
  return table.concat({
    ("# %s（generated from lua/loong/palette.lua）"):format(name),
    ('set -g status-style "bg=%s,fg=%s"'):format(p.bg_alt, p.fg),
    ('set -g status-left-style "bg=%s,fg=%s,bold"'):format(p.bg, p.red_bright),
    ('set -g status-right-style "bg=%s,fg=%s"'):format(p.bg_alt, p.muted),
    ('set -g window-status-style "fg=%s,bg=%s"'):format(p.muted, p.bg_alt),
    ('set -g window-status-current-style "fg=%s,bg=%s,bold"'):format(p.gold, p.surface),
    ('set -g window-status-activity-style "fg=%s,bg=%s,bold"'):format(p.amber, p.bg_alt),
    ('set -g pane-border-style "fg=%s"'):format(p.border),
    ('set -g pane-active-border-style "fg=%s"'):format(p.red_bright),
    ('set -g message-style "bg=%s,fg=%s,bold"'):format(p.surface2, p.gold),
    ('set -g message-command-style "bg=%s,fg=%s"'):format(p.surface2, p.fg),
    ('set -g mode-style "bg=%s,fg=%s"'):format(p.selection, p.fg),
    ('set -g clock-mode-colour "%s"'):format(p.gold),
    ('set -g copy-mode-match-style "bg=%s,fg=%s"'):format(p.amber, p.bg),
    ('set -g copy-mode-current-match-style "bg=%s,fg=%s,bold"'):format(p.ochre, p.bg),
    "",
  }, "\n")
end

-- lazygit
local function lazygit(p, name)
  local function color(v, bold)
    return bold and ('      - "%s"\n      - bold'):format(v) or ('      - "%s"'):format(v)
  end
  return table.concat({
    ("# %s（generated from lua/loong/palette.lua）"):format(name),
    "gui:",
    "  theme:",
    "    activeBorderColor:",
    color(p.red_bright, true),
    "    inactiveBorderColor:",
    color(p.border),
    "    searchingActiveBorderColor:",
    color(p.amber, true),
    "    optionsTextColor:",
    color(p.blue),
    "    selectedLineBgColor:",
    color(p.selection),
    "    inactiveViewSelectedLineBgColor:",
    color(p.bg_alt),
    "    cherryPickedCommitFgColor:",
    color(p.blue_deep),
    "    cherryPickedCommitBgColor:",
    color(p.surface),
    "    markedBaseCommitFgColor:",
    color(p.blue_deep),
    "    markedBaseCommitBgColor:",
    color(p.amber),
    "    unstagedChangesColor:",
    color(p.red),
    "    defaultFgColor:",
    color(p.fg),
    "",
  }, "\n")
end

-- delta（git config 片段）
local function delta(p, name)
  return table.concat({
    ("# %s（generated from lua/loong/palette.lua）"):format(name),
    "[delta]",
    ('    minus-style = syntax "%s"'):format(p.diff_delete),
    ('    minus-emph-style = syntax "%s"'):format(p.border),
    ('    minus-empty-line-marker-style = syntax "%s"'):format(p.border_dim),
    ('    plus-style = syntax "%s"'):format(p.diff_add),
    ('    plus-emph-style = syntax "%s"'):format(p.green_deep),
    ('    plus-empty-line-marker-style = syntax "%s"'):format(p.diff_add),
    ('    line-numbers-minus-style = "%s"'):format(p.red),
    ('    line-numbers-zero-style = "%s"'):format(p.muted),
    ('    line-numbers-plus-style = "%s"'):format(p.green),
    ('    line-numbers-left-style = "%s"'):format(p.border),
    ('    line-numbers-right-style = "%s"'):format(p.border),
    ('    file-style = "%s" bold'):format(p.gold),
    ('    file-decoration-style = "%s"'):format(p.border),
    ('    hunk-header-style = "file line-number syntax"'),
    ('    hunk-header-decoration-style = "%s"'):format(p.border),
    ('    commit-decoration-style = "%s"'):format(p.border),
    "",
  }, "\n")
end

-- btop 主题
local function btop(p, name)
  local function kv(k, v)
    return ('theme[%s]="%s"'):format(k, v)
  end
  local lines = {
    ("# %s（generated from lua/loong/palette.lua）"):format(name),
    kv("main_bg", p.bg),
    kv("main_fg", p.fg),
    kv("title", p.gold),
    kv("hi_fg", p.red_bright),
    kv("selected_bg", p.selection),
    kv("selected_fg", p.gold),
    kv("inactive_fg", p.muted),
    kv("graph_text", p.muted),
    kv("meter_bg", p.bg_alt),
    kv("proc_misc", p.blue),
    kv("cpu_box", p.border),
    kv("mem_box", p.border),
    kv("net_box", p.border),
    kv("proc_box", p.border),
    kv("div_line", p.border),
    kv("temp_start", p.green_bright),
    kv("temp_mid", p.amber),
    kv("temp_end", p.red),
    kv("cpu_start", p.green_bright),
    kv("cpu_mid", p.amber),
    kv("cpu_end", p.red),
    kv("free_start", p.red_deep),
    kv("free_mid", p.rose),
    kv("free_end", p.red),
    kv("cached_start", p.cyan),
    kv("cached_mid", p.blue),
    kv("cached_end", p.blue_deep),
    kv("available_start", p.ochre),
    kv("available_mid", p.amber),
    kv("available_end", p.gold),
    kv("used_start", p.green),
    kv("used_mid", p.green_bright),
    kv("used_end", p.gold_soft),
    kv("download_start", p.blue),
    kv("download_mid", p.cyan),
    kv("download_end", p.green),
    kv("upload_start", p.purple),
    kv("upload_mid", p.red_deep),
    kv("upload_end", p.red),
    kv("process_start", p.cyan),
    kv("process_mid", p.gold),
    kv("process_end", p.red),
    "",
  }
  -- 列表已以空串结尾，concat 后正好是一个结尾换行；不要再补，否则文件尾部多一个空行
  return table.concat(lines, "\n")
end

for _, style in ipairs(styles) do
  local p = variants.resolve(style.key)
  write("extras/windows-terminal/" .. style.file .. ".json", windows_terminal(p, style.name))
  write("extras/wezterm/" .. style.file .. ".toml", wezterm(p, style.name))
  write("extras/ghostty/" .. style.file, ghostty(p, style.name))
  write("extras/alacritty/" .. style.file .. ".yml", alacritty(p, style.name))
  write("extras/tmux/" .. style.file .. ".conf", tmux(p, style.name))
  write("extras/lazygit/" .. style.file .. ".yml", lazygit(p, style.name))
  write("extras/delta/" .. style.file .. ".gitconfig", delta(p, style.name))
  write("extras/btop/" .. style.file .. ".theme", btop(p, style.name))
end
