-- 高对比变体：仅本次渲染用 blade，不写入持久 config.variant，
-- 这样「预览 blade 后 :colorscheme loong」能回到默认（除非用户 setup 里显式指定）。
require("loong").load({ variant = "blade", from_colorscheme = true })
