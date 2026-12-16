-- 断言小工具：全部用 error() 退出，`nvim -l` 会返回非零。
local M = {}

local failed = 0
local passed = 0

function M.ok(cond, msg)
  if cond then
    passed = passed + 1
  else
    failed = failed + 1
    io.stderr:write("FAIL: " .. tostring(msg) .. "\n")
  end
end

function M.eq(actual, expected, msg)
  M.ok(actual == expected, ("%s (got %s, want %s)"):format(msg, tostring(actual), tostring(expected)))
end

--- 对比度断言
function M.contrast(fg, bg, minimum, msg)
  local ratio = require("loong.util").contrast(fg, bg)
  M.ok(ratio + 0.005 >= minimum, ("%s %.2f:1 < %.1f:1"):format(msg, ratio, minimum))
end

function M.done(name)
  if failed > 0 then
    error(("%s: %d passed, %d FAILED"):format(name, passed, failed))
  end
  print(("%s: %d passed"):format(name, passed))
end

return M
