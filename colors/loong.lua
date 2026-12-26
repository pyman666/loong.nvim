-- 显式加载「深色默认」：传 variant 而不是无参 load()，这样即使当前 'background'
-- 是 light（loong-paper 在显示），`:colorscheme loong` 也会切回深色并把
-- 'background' 同步成 dark——与 `:colorscheme loong-blade` 的行为保持一致。
-- 无参 `require("loong").load()` 仍然尊重当前 'background'（见 init.lua）。
require("loong").load({ variant = "default", from_colorscheme = true })
