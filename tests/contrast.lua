-- 对比度：三种变体都过门槛（正文 ≥ 12:1，其余 ≥ 4.5:1）。
-- 用法（仓库根目录）：nvim --headless --clean -l tests/contrast.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local t = dofile("tests/helpers.lua")

local variants = require("loong.variants")
for _, name in ipairs({ "default", "blade", "paper" }) do
  local p = variants.resolve(name)
  local tag = "[" .. name .. "] "
  t.contrast(p.fg, p.bg, 12, tag .. "Normal")
  for _, item in ipairs({
    { "Comment", p.muted },
    { "Keyword", p.purple },
    { "String", p.green },
    { "Type", p.blue },
    { "Error", p.red },
    { "Warning", p.amber },
    { "Info", p.info },
    { "Hint", p.cyan },
  }) do
    t.contrast(item[2], p.bg, 4.5, tag .. item[1])
  end
end

-- 十二时辰的点缀色（光标 / 活动 pane 框）在三个变体里都必须看得见。
-- 当前最低：default 4.26（blue_deep）/ blade 4.41（blue_deep）/ paper 4.54（orange）。
-- 门槛取 4.2 留余量；掉到 4.2 以下就该换色，别往下压。
for _, name in ipairs({ "default", "blade", "paper" }) do
  local p = variants.resolve(name)
  local tag = "[" .. name .. "] accent "
  for i = 0, 11 do
    local key = variants.accent_key("shichen", i)
    t.contrast(p[key], p.bg, 4.2, tag .. key)
  end
  t.contrast(p[variants.accent_key("cinnabar")], p.bg, 4.2, tag .. "cinnabar")
end

t.done("tests/contrast.lua")
