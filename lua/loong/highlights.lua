-- loong.nvim 高亮组
-- 结构：base（编辑器/语法/诊断） + links（treesitter / LSP） + plugins（常用插件）
local base_palette = require("loong.palette")

local M = {}

local function set(groups)
  for name, spec in pairs(groups) do
    if type(spec) == "string" then
      spec = { link = spec }
    end
    vim.api.nvim_set_hl(0, name, spec)
  end
end

function M.apply(opts, palette)
  opts = opts or {}
  local p = palette or base_palette

  local bg = opts.transparent and "NONE" or p.bg
  local nc_bg = opts.dim_inactive and p.gutter or bg

  local comment = { fg = p.muted }
  if opts.italic_comments ~= false then
    comment.italic = true
  end

  -- 关键字用绛紫，把红让给 Error / 点睛
  local keyword = { fg = p.purple }
  if opts.bold_keywords then
    keyword.bold = true
  end

  ---------------------------------------------------------------
  -- 基础 UI
  ---------------------------------------------------------------
  local base = {
    Normal = { fg = p.fg, bg = bg },
    NormalNC = { fg = p.fg, bg = nc_bg },
    NormalFloat = { fg = p.fg, bg = p.surface },
    FloatBorder = { fg = p.border, bg = p.surface },
    FloatTitle = { fg = p.gold, bg = p.surface, bold = true },
    FloatFooter = { fg = p.muted, bg = p.surface },

    -- 银朱点睛处 #1：光标
    Cursor = { fg = p.bg, bg = p.red_bright },
    lCursor = { link = "Cursor" },
    TermCursor = { link = "Cursor" },
    TermCursorNC = { fg = p.bg, bg = p.muted },

    CursorLine = { bg = p.bg_alt },
    CursorColumn = { bg = p.bg_alt },
    ColorColumn = { bg = p.bg_alt },
    CursorLineNr = { fg = p.gold, bold = true },
    LineNr = { fg = p.muted2 },
    LineNrAbove = { link = "LineNr" },
    LineNrBelow = { link = "LineNr" },
    SignColumn = { bg = bg },
    FoldColumn = { fg = p.muted, bg = bg },
    Folded = { fg = p.muted, bg = p.surface },

    VertSplit = { fg = p.border, bg = p.bg },
    WinSeparator = { fg = p.border, bg = p.bg },

    StatusLine = { fg = p.fg, bg = p.surface },
    StatusLineNC = { fg = p.muted, bg = p.bg_alt },
    WinBar = { fg = p.muted, bg = p.bg_alt },
    WinBarNC = { fg = p.muted2, bg = p.bg_alt },
    TabLine = { fg = p.muted, bg = p.bg_alt },
    TabLineFill = { bg = p.bg_alt },
    TabLineSel = { fg = p.gold, bg = p.surface, bold = true },

    Pmenu = { fg = p.fg, bg = p.surface },
    PmenuSel = { fg = p.fg, bg = p.dousha, bold = true },
    PmenuSbar = { bg = p.bg_alt },
    PmenuThumb = { bg = p.border },
    PmenuKind = { fg = p.gold, bg = p.surface },
    PmenuKindSel = { fg = p.gold, bg = p.dousha },
    PmenuExtra = { fg = p.muted, bg = p.surface },
    PmenuExtraSel = { fg = p.muted, bg = p.dousha },
    PmenuMatch = { fg = p.gold_soft, bg = p.surface },
    PmenuMatchSel = { fg = p.gold, bg = p.dousha, bold = true },

    Visual = { bg = p.selection },
    VisualNOS = { bg = p.selection },
    Search = { fg = p.bg, bg = p.amber },
    IncSearch = { fg = p.bg, bg = p.ochre },
    CurSearch = { fg = p.bg, bg = p.amber, bold = true },
    MatchParen = { fg = p.gold, bg = p.dousha, bold = true },

    NonText = { fg = p.muted2 },
    EndOfBuffer = { fg = p.bg },
    Whitespace = { fg = p.muted2 },
    SpecialKey = { fg = p.muted2 },
    Conceal = { fg = p.muted },
    Directory = { fg = p.blue },

    Title = { fg = p.gold, bold = true },
    Question = { fg = p.gold },
    MoreMsg = { fg = p.gold },
    ModeMsg = { fg = p.gold_soft, bold = true },
    MsgArea = { fg = p.fg, bg = p.bg },
    MsgSeparator = { fg = p.border, bg = p.bg },
    ErrorMsg = { fg = p.red, bold = true },
    WarningMsg = { fg = p.amber },
    WildMenu = { fg = p.bg, bg = p.gold },
    QuickFixLine = { bg = p.selection, bold = true },

    Bold = { bold = true },
    Italic = { italic = true },

    -- 拼写
    SpellBad = { undercurl = true, sp = p.red },
    SpellCap = { undercurl = true, sp = p.amber },
    SpellRare = { undercurl = true, sp = p.cyan },
    SpellLocal = { undercurl = true, sp = p.blue },

    -- diff
    DiffAdd = { bg = p.diff_add },
    DiffChange = { bg = p.diff_change },
    DiffDelete = { bg = p.diff_delete },
    DiffText = { bg = p.diff_text },
    Added = { fg = p.green_bright },
    Changed = { fg = p.gold },
    Removed = { fg = p.red },
  }

  ---------------------------------------------------------------
  -- 基础语法（给 treesitter 做 link 目标）
  ---------------------------------------------------------------
  local syntax = {
    Comment = comment,
    Constant = { fg = p.amber },
    String = { fg = p.green },
    Character = { fg = p.green },
    Number = { fg = p.amber },
    Boolean = { fg = p.amber },
    Float = { fg = p.amber },
    Identifier = { fg = p.fg },
    Function = { fg = p.gold },
    Statement = { fg = p.purple },
    Conditional = { fg = p.purple },
    Repeat = { fg = p.purple },
    Label = { fg = p.purple },
    Operator = { fg = p.rose },
    Keyword = keyword,
    Exception = { fg = p.purple },
    PreProc = { fg = p.purple },
    Include = { fg = p.purple },
    Define = { fg = p.purple },
    Macro = { fg = p.purple },
    PreCondit = { fg = p.purple },
    Type = { fg = p.blue },
    StorageClass = { fg = p.blue },
    Structure = { fg = p.blue },
    Typedef = { fg = p.blue },
    Special = { fg = p.gold_soft },
    SpecialChar = { fg = p.rose },
    Tag = { fg = p.blue },
    Delimiter = { fg = p.fg_cool },
    SpecialComment = comment,
    Debug = { fg = p.ochre },
    Underlined = { fg = p.blue, underline = true },
    Ignore = { fg = p.muted },
    Error = { fg = p.red },
    Todo = { fg = p.bg, bg = p.amber, bold = true },
  }

  ---------------------------------------------------------------
  -- diagnostics / LSP
  ---------------------------------------------------------------
  local diag = {
    DiagnosticError = { fg = p.red },
    DiagnosticWarn = { fg = p.amber },
    DiagnosticInfo = { fg = p.info },
    DiagnosticHint = { fg = p.cyan },
    DiagnosticOk = { fg = p.green },
    DiagnosticSignError = { fg = p.red },
    DiagnosticSignWarn = { fg = p.amber },
    DiagnosticSignInfo = { fg = p.info },
    DiagnosticSignHint = { fg = p.cyan },
    DiagnosticSignOk = { fg = p.green },
    DiagnosticUnderlineError = { undercurl = true, sp = p.red },
    DiagnosticUnderlineWarn = { undercurl = true, sp = p.amber },
    DiagnosticUnderlineInfo = { undercurl = true, sp = p.info },
    DiagnosticUnderlineHint = { undercurl = true, sp = p.cyan },
    DiagnosticUnderlineOk = { undercurl = true, sp = p.green },
    DiagnosticVirtualTextError = { fg = p.red, bg = p.diff_delete },
    DiagnosticVirtualTextWarn = { fg = p.amber, bg = p.diff_change },
    DiagnosticVirtualTextInfo = { fg = p.info, bg = p.surface2 },
    DiagnosticVirtualTextHint = { fg = p.cyan, bg = p.surface2 },
    DiagnosticVirtualTextOk = { fg = p.green, bg = p.diff_add },
    DiagnosticFloatingError = { fg = p.red, bg = p.surface },
    DiagnosticFloatingWarn = { fg = p.amber, bg = p.surface },
    DiagnosticFloatingInfo = { fg = p.info, bg = p.surface },
    DiagnosticFloatingHint = { fg = p.cyan, bg = p.surface },
    DiagnosticFloatingOk = { fg = p.green, bg = p.surface },

    LspReferenceText = { bg = p.selection },
    LspReferenceRead = { bg = p.selection },
    LspReferenceWrite = { bg = p.dousha, underline = true },
    LspSignatureActiveParameter = { bg = p.dousha },
    LspInlayHint = { fg = p.muted, bg = p.bg_alt, italic = true },
    LspCodeLens = { fg = p.muted },
    LspCodeLensSeparator = { fg = p.muted2 },
  }

  ---------------------------------------------------------------
  -- treesitter / LSP semantic token（link）
  ---------------------------------------------------------------
  local links = {
    -- comment / errors
    ["@comment"] = "Comment",
    ["@comment.error"] = "DiagnosticError",
    ["@comment.warning"] = "DiagnosticWarn",
    ["@comment.todo"] = "Todo",
    ["@comment.note"] = "DiagnosticInfo",
    ["@error"] = "Error",

    -- keywords
    ["@keyword"] = "Keyword",
    ["@keyword.function"] = "Keyword",
    ["@keyword.operator"] = "Operator",
    ["@keyword.import"] = "Include",
    ["@keyword.storage"] = "StorageClass",
    ["@keyword.repeat"] = "Repeat",
    ["@keyword.return"] = "Keyword",
    ["@keyword.conditional"] = "Conditional",
    ["@keyword.exception"] = "Exception",
    ["@keyword.debug"] = "Debug",
    ["@keyword.directive"] = "PreProc",
    ["@keyword.directive.define"] = "Define",
    ["@conditional"] = "Conditional",
    ["@repeat"] = "Repeat",
    ["@label"] = "Label",
    ["@include"] = "Include",
    ["@exception"] = "Exception",
    ["@preproc"] = "PreProc",
    ["@define"] = "Define",
    ["@operator"] = "Operator",

    -- punctuation
    ["@punctuation"] = "Delimiter",
    ["@punctuation.bracket"] = "Delimiter",
    ["@punctuation.delimiter"] = "Delimiter",
    ["@punctuation.special"] = "Special",

    -- literals
    ["@string"] = "String",
    ["@string.regex"] = "String",
    ["@string.escape"] = "SpecialChar",
    ["@string.special"] = "SpecialChar",
    ["@string.special.symbol"] = "Special",
    ["@string.special.url"] = "Underlined",
    ["@character"] = "Character",
    ["@character.special"] = "SpecialChar",
    ["@boolean"] = "Boolean",
    ["@number"] = "Number",
    ["@float"] = "Float",

    -- functions / types
    ["@function"] = "Function",
    ["@function.builtin"] = "Special",
    ["@function.call"] = "Function",
    ["@function.macro"] = "Macro",
    ["@function.method"] = "Function",
    ["@function.method.call"] = "Function",
    ["@constructor"] = "Special",
    ["@parameter"] = "Identifier",
    ["@parameter.reference"] = "Identifier",
    ["@type"] = "Type",
    ["@type.builtin"] = "Type",
    ["@type.definition"] = "Typedef",
    ["@type.qualifier"] = "StorageClass",
    ["@attribute"] = "PreProc",
    ["@field"] = "Identifier",
    ["@property"] = "Identifier",
    ["@method"] = "Function",

    -- variables / constants / modules
    ["@variable"] = "Identifier",
    ["@variable.builtin"] = "Special",
    ["@variable.parameter"] = "Identifier",
    ["@variable.parameter.builtin"] = "Special",
    ["@variable.member"] = "Identifier",
    ["@constant"] = "Constant",
    ["@constant.builtin"] = "Special",
    ["@constant.macro"] = "Macro",
    ["@module"] = "Structure",
    ["@namespace"] = "Structure",

    -- tags
    ["@tag"] = "Tag",
    ["@tag.attribute"] = "Identifier",
    ["@tag.delimiter"] = "Delimiter",

    -- diff
    ["@diff.plus"] = "Added",
    ["@diff.minus"] = "Removed",
    ["@diff.delta"] = "Changed",

    -- markup (markdown 等)
    ["@markup.strong"] = "Bold",
    ["@markup.emphasis"] = "Italic",
    ["@markup.italic"] = "Italic",
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.underline"] = { underline = true },
    ["@markup.heading"] = { fg = p.gold, bold = true },
    ["@markup.heading.1"] = { fg = p.gold, bold = true },
    ["@markup.heading.2"] = { fg = p.gold_soft, bold = true },
    ["@markup.heading.3"] = { fg = p.amber, bold = true },
    ["@markup.heading.4"] = { fg = p.blue, bold = true },
    ["@markup.heading.5"] = { fg = p.cyan, bold = true },
    ["@markup.heading.6"] = { fg = p.purple, bold = true },
    ["@markup.quote"] = { fg = p.muted, italic = true },
    ["@markup.math"] = { fg = p.gold_soft },
    ["@markup.link"] = { fg = p.blue, underline = true },
    ["@markup.link.label"] = { fg = p.gold_soft },
    ["@markup.link.url"] = { fg = p.blue_deep, underline = true },
    ["@markup.raw"] = { fg = p.gold_soft },
    ["@markup.raw.block"] = { fg = p.fg },
    ["@markup.list"] = { fg = p.gold },
    ["@markup.list.checked"] = { fg = p.green_bright },
    ["@markup.list.unchecked"] = { fg = p.muted },
    ["@markup.environment"] = { fg = p.purple },
    ["@markup.environment.name"] = { fg = p.blue },
    ["@text"] = "Normal",
    ["@text.literal"] = { fg = p.gold_soft },
    ["@text.reference"] = { fg = p.blue },
    ["@text.title"] = { fg = p.gold, bold = true },
    ["@text.uri"] = { fg = p.blue_deep, underline = true },

    -- LSP semantic tokens
    ["@lsp.type.class"] = "@type",
    ["@lsp.type.enum"] = "@type",
    ["@lsp.type.enumMember"] = "@constant",
    ["@lsp.type.interface"] = "@type",
    ["@lsp.type.struct"] = "@type",
    ["@lsp.type.type"] = "@type",
    ["@lsp.type.typeParameter"] = "@type",
    ["@lsp.type.function"] = "@function",
    ["@lsp.type.method"] = "@function.method",
    ["@lsp.type.variable"] = "@variable",
    ["@lsp.type.property"] = "@property",
    ["@lsp.type.parameter"] = "@parameter",
    ["@lsp.type.keyword"] = "@keyword",
    ["@lsp.type.comment"] = "@comment",
    ["@lsp.type.string"] = "@string",
    ["@lsp.type.number"] = "@number",
    ["@lsp.type.operator"] = "@operator",
    ["@lsp.type.namespace"] = "@namespace",
    ["@lsp.type.macro"] = "@constant.macro",
    ["@lsp.type.decorator"] = "@attribute",
  }

  ---------------------------------------------------------------
  -- 常用插件
  ---------------------------------------------------------------
  local plugins = {
    -- snacks dashboard
    SnacksDashboardHeader = { fg = p.gold, bold = true },
    SnacksDashboardIcon = { fg = p.purple },
    SnacksDashboardKey = { fg = p.gold, bold = true },
    SnacksDashboardDesc = { fg = p.fg },
    SnacksDashboardDir = { fg = p.muted },
    SnacksDashboardFile = { fg = p.fg },
    SnacksDashboardFooter = { fg = p.muted, italic = true },
    SnacksDashboardTitle = { fg = p.gold, bold = true },
    SnacksDashboardSpecial = { fg = p.gold },
    SnacksDashboardNormal = { fg = p.fg, bg = bg },
    SnacksDashboardTerminal = { fg = p.fg, bg = bg },
    SnacksDashboardSel = { fg = p.gold, bg = p.dousha },
    SnacksDim = { fg = p.muted2 },

    -- snacks picker 的窗口壳
    SnacksPicker = { fg = p.fg, bg = p.bg },
    SnacksPickerBox = { fg = p.fg, bg = p.surface },
    SnacksPickerBorder = { fg = p.border, bg = p.surface },
    SnacksPickerTitle = { fg = p.gold, bg = p.surface, bold = true },
    SnacksPickerInput = { fg = p.fg, bg = p.bg_alt },
    SnacksPickerInputBorder = { fg = p.border, bg = p.bg_alt },
    SnacksPickerListCursorLine = { bg = p.dousha },
    SnacksPickerMatch = { fg = p.gold_soft, bold = true },
    SnacksPickerDir = { fg = p.muted },
    SnacksPickerFile = { fg = p.fg },
    SnacksPickerIcon = { fg = p.gold },
    SnacksPickerPrompt = { fg = p.gold },
    SnacksPickerSearch = { fg = p.bg, bg = p.amber },

    -- which-key
    WhichKey = { fg = p.gold },
    WhichKeyGroup = { fg = p.purple },
    WhichKeyDesc = { fg = p.fg },
    WhichKeySeparator = { fg = p.muted2 },
    WhichKeyFloat = { bg = p.surface },
    WhichKeyBorder = { fg = p.border, bg = p.surface },
    WhichKeyValue = { fg = p.muted },
    WhichKeyTitle = { fg = p.gold, bg = p.surface, bold = true },

    -- lazy.nvim
    LazyNormal = { fg = p.fg, bg = p.bg },
    LazyButton = { fg = p.fg, bg = p.surface },
    LazyButtonActive = { fg = p.bg, bg = p.gold, bold = true },
    LazyH1 = { fg = p.bg, bg = p.gold, bold = true },
    LazyH2 = { fg = p.gold, bold = true },
    LazySpecial = { fg = p.gold },
    LazyCommit = { fg = p.gold },
    LazyDimmed = { fg = p.muted },
    LazyProp = { fg = p.rose },
    LazyNoCond = { fg = p.purple },
    LazyProgressDone = { fg = p.gold, bold = true },
    LazyProgressTodo = { fg = p.muted2 },
    LazyUrl = { fg = p.blue, underline = true },
    LazyLocal = { fg = p.amber },

    -- bufferline
    BufferLineFill = { bg = p.bg_alt },
    BufferLineBackground = { fg = p.muted, bg = p.bg_alt },
    BufferLineBuffer = { fg = p.muted, bg = p.bg_alt },
    BufferLineBufferVisible = { fg = p.fg, bg = p.surface },
    BufferLineBufferSelected = { fg = p.gold, bg = p.bg, bold = true },
    BufferLineModified = { fg = p.amber, bg = p.bg_alt },
    BufferLineModifiedSelected = { fg = p.amber, bg = p.bg },
    BufferLineModifiedVisible = { fg = p.amber, bg = p.surface },
    BufferLineIndicatorSelected = { fg = p.gold, bg = p.bg },
    BufferLineIndicatorVisible = { fg = p.border, bg = p.surface },
    BufferLineSeparator = { fg = p.bg_alt, bg = p.bg_alt },
    BufferLineSeparatorSelected = { fg = p.bg, bg = p.bg },
    BufferLineSeparatorVisible = { fg = p.surface, bg = p.surface },
    BufferLineCloseButton = { fg = p.muted, bg = p.bg_alt },
    BufferLineCloseButtonSelected = { fg = p.fg, bg = p.bg },
    BufferLineCloseButtonVisible = { fg = p.muted, bg = p.surface },
    BufferLineTab = { fg = p.muted, bg = p.bg_alt },
    BufferLineTabSelected = { fg = p.gold, bg = p.surface },
    BufferLineTabClose = { fg = p.muted, bg = p.bg_alt },
    BufferLineTabSeparator = { fg = p.bg_alt, bg = p.bg_alt },
    BufferLinePick = { fg = p.bg, bg = p.gold, bold = true },
    BufferLinePickSelected = { fg = p.bg, bg = p.gold, bold = true },
    BufferLineDuplicate = { fg = p.muted, italic = true },
    BufferLineDuplicateSelected = { fg = p.muted, italic = true },
    BufferLineDiagnostic = { fg = p.amber },
    BufferLineDiagnosticSelected = { fg = p.amber, bold = true },
    BufferLineError = { fg = p.red },
    BufferLineErrorSelected = { fg = p.red, bold = true },
    BufferLineWarning = { fg = p.amber },
    BufferLineWarningSelected = { fg = p.amber, bold = true },
    BufferLineInfo = { fg = p.info },
    BufferLineInfoSelected = { fg = p.info, bold = true },
    BufferLineHint = { fg = p.cyan },
    BufferLineHintSelected = { fg = p.cyan, bold = true },
    BufferLineOffsetSeparator = { fg = p.border, bg = p.bg_alt },
    BufferLineTruncMarker = { fg = p.muted, bg = p.bg_alt },

    -- gitsigns
    GitSignsAdd = { fg = p.green },
    GitSignsChange = { fg = p.gold },
    GitSignsDelete = { fg = p.red },
    GitSignsTopdelete = { fg = p.red },
    GitSignsChangedelete = { fg = p.amber },
    GitSignsUntracked = { fg = p.muted },
    GitSignsAddNr = { fg = p.green },
    GitSignsChangeNr = { fg = p.gold },
    GitSignsDeleteNr = { fg = p.red },
    GitSignsAddLn = { bg = p.diff_add },
    GitSignsChangeLn = { bg = p.diff_change },
    GitSignsDeleteLn = { bg = p.diff_delete },

    -- trouble
    TroubleNormal = { fg = p.fg, bg = p.bg },
    TroubleNormalNC = { fg = p.fg, bg = p.bg_alt },
    TroubleText = { fg = p.fg },
    TroubleCount = { fg = p.gold, bg = p.dousha },
    TroubleIndent = { fg = p.muted2 },
    TroubleFile = { fg = p.fg, bold = true },
    TroubleSource = { fg = p.muted },
    TroubleCode = { fg = p.muted },
    TroubleFoldIcon = { fg = p.purple },
    TroubleIconError = { fg = p.red },
    TroubleIconWarning = { fg = p.amber },
    TroubleIconInformation = { fg = p.info },
    TroubleIconHint = { fg = p.cyan },
    TroubleIconFile = { fg = p.blue },
    TroubleIconModule = { fg = p.gold },
    TroubleIconNamespace = { fg = p.gold },
    TroubleIconFunction = { fg = p.gold },
    TroubleIconMethod = { fg = p.gold },
    TroubleIconVariable = { fg = p.fg },
    TroubleIconConstant = { fg = p.amber },
    TroubleIconClass = { fg = p.blue },
    TroubleIconStruct = { fg = p.blue },
    TroubleIconInterface = { fg = p.blue },
    TroubleIconEnum = { fg = p.blue },

    -- ibl (indent-blankline)
    IblIndent = { fg = p.muted2 },
    IblScope = { fg = p.border },
    IblWhitespace = { fg = p.muted2 },

    -- noice
    NoiceCmdline = { fg = p.fg, bg = p.surface },
    NoiceCmdlineIcon = { fg = p.gold },
    NoiceCmdlineIconSearch = { fg = p.gold },
    NoiceCmdlinePopup = { fg = p.fg, bg = p.surface },
    NoiceCmdlinePopupBorder = { fg = p.border, bg = p.surface },
    NoiceCmdlinePopupTitle = { fg = p.gold, bg = p.surface, bold = true },
    NoiceConfirm = { fg = p.fg, bg = p.surface },
    NoiceConfirmBorder = { fg = p.border, bg = p.surface },
    NoicePopup = { fg = p.fg, bg = p.surface },
    NoicePopupBorder = { fg = p.border, bg = p.surface },
    NoicePopupmenu = { fg = p.fg, bg = p.surface },
    NoicePopupmenuBorder = { fg = p.border, bg = p.surface },
    NoicePopupmenuMatch = { fg = p.gold_soft, bold = true },
    NoiceMini = { fg = p.muted, bg = p.bg_alt },
    NoiceFormatProgressDone = { fg = p.gold, bg = p.bg_alt },
    NoiceFormatProgressTodo = { fg = p.muted2, bg = p.bg_alt },

    -- nvim-notify
    NotifyERRORBorder = { fg = p.red },
    NotifyWARNBorder = { fg = p.amber },
    NotifyINFOBorder = { fg = p.info },
    NotifyDEBUGBorder = { fg = p.muted },
    NotifyTRACEBorder = { fg = p.purple },
    NotifyERRORIcon = { fg = p.red },
    NotifyWARNIcon = { fg = p.amber },
    NotifyINFOIcon = { fg = p.info },
    NotifyDEBUGIcon = { fg = p.muted },
    NotifyTRACEIcon = { fg = p.purple },
    NotifyERRORTitle = { fg = p.red, bold = true },
    NotifyWARNTitle = { fg = p.amber, bold = true },
    NotifyINFOTitle = { fg = p.info, bold = true },
    NotifyDEBUGTitle = { fg = p.muted, bold = true },
    NotifyTRACETitle = { fg = p.purple, bold = true },
    NotifyERRORBody = { fg = p.fg },
    NotifyWARNBody = { fg = p.fg },
    NotifyINFOBody = { fg = p.fg },
    NotifyDEBUGBody = { fg = p.fg },
    NotifyTRACEBody = { fg = p.fg },

    -- blink.cmp（补全）
    BlinkCmpMenu = { fg = p.fg, bg = p.surface },
    BlinkCmpMenuBorder = { fg = p.border, bg = p.surface },
    BlinkCmpMenuSelection = { fg = p.fg, bg = p.dousha, bold = true },
    BlinkCmpDocWindow = { fg = p.fg, bg = p.surface },
    BlinkCmpDocWindowBorder = { fg = p.border, bg = p.surface },
    BlinkCmpDoc = { fg = p.fg, bg = p.surface },
    BlinkCmpSignature = { fg = p.fg, bg = p.surface },
    BlinkCmpSignatureBorder = { fg = p.border, bg = p.surface },
    BlinkCmpSignatureActiveParameter = { fg = p.gold, bg = p.dousha, bold = true },
    BlinkCmpGhostText = { fg = p.muted2, italic = true },
    BlinkCmpLabel = { fg = p.muted },
    BlinkCmpLabelDescription = { fg = p.muted2 },
    BlinkCmpLabelMatch = { fg = p.gold_soft, bold = true },
    BlinkCmpKind = { fg = p.gold },
    BlinkCmpKindBuiltin = { fg = p.gold_soft },
    BlinkCmpKindClass = { fg = p.blue },
    BlinkCmpKindColor = { fg = p.rose },
    BlinkCmpKindConstant = { fg = p.amber },
    BlinkCmpKindEnum = { fg = p.blue },
    BlinkCmpKindEnumMember = { fg = p.amber },
    BlinkCmpKindEvent = { fg = p.purple },
    BlinkCmpKindField = { fg = p.fg },
    BlinkCmpKindFile = { fg = p.blue },
    BlinkCmpKindFolder = { fg = p.blue },
    BlinkCmpKindFunction = { fg = p.gold },
    BlinkCmpKindInterface = { fg = p.blue },
    BlinkCmpKindKeyword = { fg = p.purple },
    BlinkCmpKindMethod = { fg = p.gold },
    BlinkCmpKindModule = { fg = p.blue },
    BlinkCmpKindNamespace = { fg = p.blue },
    BlinkCmpKindProperty = { fg = p.fg },
    BlinkCmpKindSnippet = { fg = p.cyan },
    BlinkCmpKindText = { fg = p.fg },
    BlinkCmpKindUnit = { fg = p.amber },
    BlinkCmpKindValue = { fg = p.amber },
    BlinkCmpKindVariable = { fg = p.fg },

    -- snacks explorer（文件树，复用 picker 的窗口壳）
    SnacksExplorerNormal = { fg = p.fg, bg = p.bg },
    SnacksExplorerWin = { fg = p.fg, bg = p.bg },
    SnacksExplorerBorder = { fg = p.border, bg = p.bg },
    SnacksExplorerTitle = { fg = p.gold, bg = p.bg, bold = true },
    SnacksExplorerSlashes = { fg = p.muted2 },
    SnacksExplorerHidden = { fg = p.muted2 },
    SnacksExplorerIndent = { fg = p.muted2 },
    SnacksExplorerGuide = { fg = p.muted2 },
    SnacksExplorerOpen = { fg = p.gold },
    SnacksExplorerClose = { fg = p.muted },
    SnacksExplorerFile = { fg = p.fg },
    SnacksExplorerDir = { fg = p.blue, bold = true },
    SnacksExplorerDirOpen = { fg = p.blue, bold = true },
    SnacksExplorerGitAdded = { fg = p.green },
    SnacksExplorerGitUntracked = { fg = p.cyan },
    SnacksExplorerGitModified = { fg = p.amber },
    SnacksExplorerGitDeleted = { fg = p.red },
    SnacksExplorerGitRenamed = { fg = p.purple },
    SnacksExplorerDiagnosticError = { fg = p.red },
    SnacksExplorerDiagnosticWarn = { fg = p.amber },
  }

  set(base)
  set(syntax)
  set(diag)
  set(links)
  set(plugins)
end

return M
