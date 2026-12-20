-- :checkhealth loong 的冒烟 + 覆盖正在显示的色板（含 on_colors 的改动）。
-- 用法（仓库根目录）：nvim --headless --clean -l tests/health.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local t = dofile("tests/helpers.lua")
vim.cmd("colorscheme loong")

--- 抓 health 输出：把 h.ok / warn / error / info 换成收集器，返回纯文本
local function capture()
  local h = vim.health or require("vim.health")
  local out = {}
  local orig = { start = h.start, ok = h.ok, warn = h.warn, error = h.error, info = h.info }
  h.start = function() end
  h.ok = function(msg)
    out[#out + 1] = "ok " .. tostring(msg)
  end
  h.warn = function(msg)
    out[#out + 1] = "warn " .. tostring(msg)
  end
  h.error = function(msg)
    out[#out + 1] = "err " .. tostring(msg)
  end
  h.info = function(msg)
    out[#out + 1] = "info " .. tostring(msg)
  end
  local ran, err = pcall(require("loong.health").check)
  for k, v in pairs(orig) do
    h[k] = v
  end
  return ran, err, table.concat(out, "\n")
end

local ran, err, text = capture()
t.ok(ran, ":checkhealth loong 报错: " .. tostring(err))
t.ok(text:find("[default]", 1, true) ~= nil, "health 应检查三个默认变体")
t.ok(text:find("[active]", 1, true) ~= nil, "health 应检查正在显示的色板")
t.ok(text:find("err ", 1, true) == nil, "checkhealth 不应报 error")
t.ok(text:find("warn [active] 注释", 1, true) == nil, "默认色板的注释对比度应达标")

-- on_colors 把注释改成跟背景同色：三个默认变体都测不出来，只有 [active] 那组能抓到
require("loong").setup({
  on_colors = function(c)
    c.muted = c.bg
  end,
})
local ran2, err2, text2 = capture()
t.ok(ran2, ":checkhealth loong 在 on_colors 之后报错: " .. tostring(err2))
t.ok(
  text2:find("warn [active] 注释", 1, true) ~= nil,
  "on_colors 改坏对比度时 [active] 那组必须报 warn"
)

t.done("tests/health.lua")
