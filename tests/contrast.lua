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

t.done("tests/contrast.lua")
