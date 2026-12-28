local M = {}

local c = require("submonokai.palette")

M.setup = function(opts)
  opts = opts or {}
  return {
    -- Editor UI
    Normal = { fg = c.fg, bg = c.bg },
    NormalNC = { fg = c.fg, bg = c.black },  -- Dimmed background for inactive windows
    NormalFloat = { link = "Normal" },
    Cursor = { fg = c.bg, bg = c.fg },
    CursorLine = { bg = c.cursorline },
    CursorLineNr = { fg = c.yellow },
    CursorColumn = { link = "CursorLine" },
    ColorColumn = { link = "CursorLine" },
    LineNr = { fg = c.linenr, bg = c.black },
    SignColumn = { bg = c.black },
    WinSeparator = { fg = c.orange },
    Folded = { fg = c.comment, bg = c.fold },
    FoldColumn = { fg = c.comment },
    NonText = { fg = c.nontext },
    SpecialKey = { fg = c.orange },
    EndOfBuffer = { fg = c.bg },

    -- Search
    Search = { fg = c.black, bg = c.yellow },
    IncSearch = { fg = c.black, bg = c.orange },
    CurSearch = { link = "IncSearch" },

    -- Yank highlight
    YankHighlight = { fg = c.black, bg = c.yellow },

    -- Selection
    Visual = { bg = c.selection },
    VisualNOS = { link = "Visual" },

    -- Popup menu
    Pmenu = { fg = c.fg, bg = c.sidebar },
    PmenuSel = { fg = c.fg, bg = c.menu_sel },
    PmenuSbar = { bg = c.sidebar },
    PmenuThumb = { bg = c.selection },

    -- Status/Tab line
    StatusLine = { fg = c.fg, bg = c.statusline },
    StatusLineNC = { fg = c.comment, bg = c.statusline },
    TabLine = { fg = c.comment, bg = c.statusline },
    TabLineSel = { fg = c.fg, bg = c.bg },
    TabLineFill = { bg = c.statusline },
    WildMenu = { fg = c.black, bg = c.yellow },

    -- Messages
    ErrorMsg = { fg = c.red },
    WarningMsg = { fg = c.orange },
    OkMsg = { link = "DiagnosticOk" },
    MoreMsg = { fg = c.yellow },
    ModeMsg = { fg = c.yellow, bold = true },
    Question = { fg = c.yellow },

    -- Spelling
    SpellBad = { undercurl = true, sp = c.red },
    SpellCap = { undercurl = true, sp = c.blue },
    SpellLocal = { undercurl = true, sp = c.cyan },
    SpellRare = { undercurl = true, sp = c.magenta },

    -- Matching
    MatchParen = { fg = c.fg, bg = c.selection, bold = true },

    -- Diff
    DiffAdd = { fg = c.yellow, bg = c.bg },
    DiffChange = { fg = c.orange, bg = c.bg },
    DiffDelete = { fg = c.red, bg = c.bg },
    DiffText = { fg = c.yellow, bg = c.selection },
    Added = { fg = c.yellow },
    Changed = { fg = c.orange },
    Removed = { fg = c.red },
    diffAdded = { fg = c.yellow },
    diffRemoved = { link = "DiffDelete" },
    diffChanged = { link = "DiffChange" },
    diffFile = { fg = c.cyan },
    diffNewFile = { link = "diffAdded" },
    diffOldFile = { link = "DiffDelete" },

    -- Misc
    Directory = { fg = c.cyan },
    Title = { fg = c.red, bold = true },
    Conceal = { fg = c.comment },
    FloatBorder = { fg = c.grey },

    -- QuickFix/Location Lists
    QuickFixLine = { bg = c.selection },
    qfLineNr = { fg = c.yellow },
    qfFileName = { fg = c.cyan },

    -- Window/Buffer Management
    WinBar = { link = "Normal" },
    WinBarNC = { fg = c.comment, bg = c.bg },

    -- Syntax (simplified - 5 main colors)
    Comment = { fg = c.comment, italic = opts.italic_comments ~= false },
    Constant = { fg = c.cyan },
    String = { fg = c.yellow },
    Character = { link = "String" },
    Number = { fg = c.blue },
    Boolean = { link = "Constant" },
    Float = { link = "Number" },
    Identifier = { fg = c.fg },
    Function = { fg = c.yellow },
    Statement = { fg = c.red },
    Conditional = { link = "Statement" },
    Repeat = { link = "Statement" },
    Label = { fg = c.blue },
    Operator = { fg = c.magenta },
    Keyword = { fg = c.cyan },
    Exception = { fg = c.magenta },
    PreProc = { fg = c.cyan },
    Include = { link = "PreProc" },
    Define = { link = "PreProc" },
    Macro = { link = "PreProc" },
    PreCondit = { link = "PreProc" },
    Type = { fg = c.orange },
    StorageClass = { link = "Keyword" },
    Structure = { fg = c.white },
    Typedef = { link = "Keyword" },
    Special = { fg = c.magenta },
    SpecialChar = { fg = c.orange },
    Tag = { link = "Special" },
    Delimiter = { fg = c.fg },
    SpecialComment = { link = "Comment" },
    Debug = { fg = c.red },
    Underlined = { underline = true },
    Ignore = { link = "Comment" },
    Error = { fg = c.red },
    Todo = { fg = c.orange, bold = true },

    -- TreeSitter highlights (simplified)
    ["@comment"] = { link = "Comment" },
    ["@punctuation.delimiter"] = { link = "Delimiter" },
    ["@punctuation.bracket"] = { link = "@punctuation.delimiter" },
    ["@punctuation.special"] = { link = "@punctuation.delimiter" },

    ["@constant"] = { link = "Constant" },
    ["@constant.builtin"] = { link = "@constant" },
    ["@string"] = { link = "String" },
    ["@string.regexp"] = { fg = c.orange },
    ["@string.escape"] = { link = "SpecialChar" },
    ["@string.special"] = { link = "@string.regexp" },
    ["@string.documentation"] = { fg = c.comment },
    ["@character"] = { link = "Character" },
    ["@number"] = { link = "Number" },
    ["@number.float"] = { link = "Float" },
    ["@boolean"] = { link = "Boolean" },

    ["@function"] = { link = "Function" },
    ["@function.builtin"] = { fg = c.cyan },
    ["@constructor"] = { fg = c.cyan },

    ["@keyword"] = { link = "Keyword" },
    ["@keyword.operator"] = { fg = c.red },
    ["@keyword.return"] = { link = "Statement" },
    ["@keyword.conditional"] = { link = "Conditional" },
    ["@keyword.repeat"] = { link = "Repeat" },
    ["@keyword.exception"] = { link = "Exception" },
    ["@label"] = { link = "Label" },
    ["@operator"] = { link = "Operator" },

    ["@type"] = { link = "Type" },
    ["@type.builtin"] = { link = "@type" },
    ["@module"] = { fg = c.yellow },
    ["@attribute"] = { fg = c.yellow },

    ["@variable"] = { link = "Identifier" },
    ["@variable.builtin"] = { fg = c.red },
    ["@variable.parameter"] = { fg = c.orange },
    ["@property"] = { link = "@variable" },

    -- Markup
    ["@markup.strong"] = { bold = true },
    ["@markup.italic"] = { italic = true },
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.underline"] = { underline = true },
    ["@markup.heading"] = { fg = c.orange, bold = true },
    ["@markup.link"] = { fg = c.cyan, underline = true },
    ["@markup.link.label"] = { fg = c.cyan },
    ["@markup.heading.1.markdown_inline"] = { fg = c.cyan, bold = true },
    ["@markup.heading.2.markdown_inline"] = { link = "@markup.heading.1.markdown_inline" },
    ["@markup.heading.3.markdown_inline"] = { link = "@markup.heading.1.markdown_inline" },
    ["@markup.heading.4.markdown_inline"] = { link = "@markup.heading.1.markdown_inline" },
    ["@markup.heading.5.markdown_inline"] = { link = "@markup.heading.1.markdown_inline" },
    ["@markup.heading.6.markdown_inline"] = { link = "@markup.heading.1.markdown_inline" },
    ["@markup.list"] = { fg = c.red },
    ["@markup.list.checked"] = { fg = c.yellow },
    ["@markup.list.unchecked"] = { fg = c.comment },
    ["@markup.quote"] = { fg = c.comment, italic = true },
    ["@markup.raw"] = { fg = c.yellow },

    ["@tag"] = { link = "Tag" },
    ["@tag.attribute"] = { fg = c.yellow },
    ["@tag.delimiter"] = { link = "Delimiter" },

    -- Language-specific TreeSitter highlights
    -- Python
    ["@attribute.python"] = { fg = c.yellow, italic = true },
    ["@attribute.builtin.python"] = { link = "@attribute.python" },

    -- Lua
    ["@keyword.luadoc"] = { fg = c.magenta, italic = true },

    -- JSON/JSONC
    ["@label.json"] = { fg = c.red },
    ["@label.jsonc"] = { link = "@label.json" },

    -- Go/C labels
    ["@label.c"] = { fg = c.cyan, italic = true },
    ["@label.go"] = { link = "@label.c" },

    -- TypeScript/JavaScript
    ["@keyword.import"] = { link = "Include" },
    ["@keyword.coroutine"] = { fg = c.red },

    -- HTML/JSX
    ["@tag.builtin"] = { link = "@tag" },

    -- Additional TreeSitter groups
    ["@character.special"] = { link = "Special" },

    -- LSP Semantic tokens
    -- Types
    ["@lsp.type.class"] = { link = "Type" },
    ["@lsp.type.decorator"] = { link = "@attribute" },
    ["@lsp.type.enum"] = { link = "@lsp.type.class" },
    ["@lsp.type.enumMember"] = { link = "Constant" },
    ["@lsp.type.interface"] = { link = "@lsp.type.class" },
    ["@lsp.type.namespace"] = { link = "@module" },
    ["@lsp.type.parameter"] = { link = "@variable.parameter" },
    ["@lsp.type.property"] = { link = "Identifier" },
    ["@lsp.type.struct"] = { link = "@lsp.type.class" },
    ["@lsp.type.type"] = { link = "@lsp.type.class" },
    ["@lsp.type.typeParameter"] = { link = "@lsp.type.parameter" },
    ["@lsp.type.variable"] = { link = "Identifier" },

    -- Functions and Methods
    ["@lsp.type.function"] = { link = "Function" },
    ["@lsp.type.method"] = { link = "@lsp.type.function" },
    ["@lsp.type.macro"] = { fg = c.cyan },

    -- Keywords and Language Constructs
    ["@lsp.type.keyword"] = { link = "Keyword" },
    ["@lsp.type.comment"] = { link = "Comment" },
    ["@lsp.type.operator"] = { link = "Operator" },
    ["@lsp.type.modifier"] = { fg = c.cyan },

    -- Literals
    ["@lsp.type.string"] = { link = "String" },
    ["@lsp.type.number"] = { link = "Number" },
    ["@lsp.type.boolean"] = { link = "Boolean" },
    ["@lsp.type.regexp"] = { link = "@string.regexp" },

    -- Additional LSP Types
    ["@lsp.type.event"] = { fg = c.orange },
    ["@lsp.type.formatSpecifier"] = { fg = c.magenta },
    ["@lsp.type.escapeSequence"] = { fg = c.magenta },
    ["@lsp.type.label"] = { fg = c.cyan },
    ["@lsp.type.selfKeyword"] = { fg = c.magenta },
    ["@lsp.type.selfParameter"] = { fg = c.magenta },

    -- LSP Modifiers
    ["@lsp.mod.deprecated"] = { strikethrough = true },
    ["@lsp.mod.mutable"] = { underline = true },
    ["@lsp.mod.unsafe"] = { fg = c.red, bold = true },

    -- Type-Modifier Combinations (for built-in/standard library items)
    ["@lsp.typemod.function.defaultLibrary"] = { fg = c.cyan },
    ["@lsp.typemod.method.defaultLibrary"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.defaultLibrary"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.readonly"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.constant"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.property.readonly"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.class.defaultLibrary"] = { link = "@lsp.type.class" },
    ["@lsp.typemod.type.defaultLibrary"] = { link = "@lsp.type.class" },
    ["@lsp.typemod.parameter.readonly"] = { link = "@lsp.type.parameter" },

    -- Language-specific semantic tokens
    ["@lsp.typemod.function.builtin"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.global"] = { fg = c.fg },
    ["@lsp.typemod.variable.static"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.method.static"] = { link = "@lsp.typemod.function.defaultLibrary" },

    -- LSP References and Signatures
    LspReferenceText = { bg = c.selection, underline = true },
    LspReferenceRead = { link = "LspReferenceText" },
    LspReferenceWrite = { link = "LspReferenceText" },
    LspSignatureActiveParameter = { bg = c.selection },
    LspSignatureHintVirtualText = { fg = c.cyan, bold = true },
    LspInlayHint = { fg = c.comment, italic = true },

    -- Diagnostics
    DiagnosticError = { fg = c.diag_error },
    DiagnosticWarn = { fg = c.diag_warn },
    DiagnosticInfo = { fg = c.diag_info },
    DiagnosticHint = { fg = c.diag_hint },
    DiagnosticOk = { fg = c.yellow },
    DiagnosticUnderlineError = { undercurl = true, sp = c.diag_error },
    DiagnosticUnderlineWarn = { undercurl = true, sp = c.diag_warn },
    DiagnosticUnderlineInfo = { undercurl = true, sp = c.diag_info },
    DiagnosticUnderlineHint = { undercurl = true, sp = c.diag_hint },
    DiagnosticUnderlineOk = { undercurl = true, sp = c.yellow },
    DiagnosticSignError = { link = "DiagnosticError" },
    DiagnosticSignWarn = { link = "DiagnosticWarn" },
    DiagnosticSignInfo = { link = "DiagnosticInfo" },
    DiagnosticSignHint = { link = "DiagnosticHint" },
    DiagnosticVirtualTextError = { link = "DiagnosticError" },
    DiagnosticVirtualTextWarn = { link = "DiagnosticWarn" },
    DiagnosticVirtualTextInfo = { link = "DiagnosticInfo" },
    DiagnosticVirtualTextHint = { link = "DiagnosticHint" },
    DiagnosticFloatingError = { link = "DiagnosticError" },
    DiagnosticFloatingWarn = { link = "DiagnosticWarn" },
    DiagnosticFloatingInfo = { link = "DiagnosticInfo" },
    DiagnosticFloatingHint = { link = "DiagnosticHint" },
    DiagnosticUnnecessary = { undercurl = true, sp = c.comment, italic = true },

    -- Git Signs
    GitSignsAdd = { fg = c.yellow },
    GitSignsChange = { fg = c.orange },
    GitSignsDelete = { fg = c.red },
    GitSignsAddLn = { fg = c.black, bg = c.yellow },
    GitSignsChangeLn = { fg = c.black, bg = c.orange },
    GitSignsDeleteLn = { fg = c.black, bg = c.red },
    GitSignsCurrentLineBlame = { fg = c.comment },

    -- NvimTree
    NvimTreeNormal = { fg = c.fg, bg = c.sidebar },
    NvimTreeRootFolder = { fg = c.magenta, bold = true },
    NvimTreeGitDirty = { fg = c.orange },
    NvimTreeGitNew = { fg = c.yellow },
    NvimTreeFolderIcon = { fg = c.cyan },
    NvimTreeIndentMarker = { fg = c.nontext },
    NvimTreeEmptyFolderName = { fg = c.comment },
    NvimTreeFolderName = { fg = c.fg },
    NvimTreeSpecialFile = { fg = c.cyan, underline = true },
    NvimTreeOpenedFolderName = { link = "NvimTreeFolderName" },
    NvimTreeCursorLine = { link = "Visual" },
    NvimTreeVertSplit = { fg = c.sidebar, bg = c.sidebar },

    -- Telescope
    TelescopeNormal = { link = "Normal" },
    TelescopeBorder = { fg = c.grey },
    TelescopePromptPrefix = { fg = c.magenta },
    TelescopeSelectionCaret = { link = "TelescopePromptPrefix" },
    TelescopeSelection = { link = "Visual" },
    TelescopeMatching = { fg = c.yellow, bold = true },

    -- nvim-cmp
    CmpItemAbbr = { fg = c.fg },
    CmpItemAbbrMatch = { fg = c.yellow, bold = true },
    CmpItemAbbrMatchFuzzy = { link = "CmpItemAbbrMatch" },
    CmpItemKind = { fg = c.cyan },
    CmpItemMenu = { fg = c.comment },
    CmpItemKindMethod = { fg = c.yellow },
    CmpItemKindFunction = { link = "CmpItemKindMethod" },
    CmpItemKindConstructor = { link = "CmpItemKind" },
    CmpItemKindVariable = { link = "CmpItemAbbr" },
    CmpItemKindClass = { link = "CmpItemKind" },
    CmpItemKindInterface = { link = "CmpItemKind" },
    CmpItemKindModule = { link = "CmpItemAbbr" },
    CmpItemKindProperty = { link = "CmpItemAbbr" },
    CmpItemKindKeyword = { link = "CmpItemKind" },
    CmpItemKindText = { link = "CmpItemAbbr" },
    CmpItemKindSnippet = { fg = c.orange },
    CmpItemKindConstant = { link = "CmpItemKind" },

    -- Indent Blankline (old and new plugin versions)
    IndentBlanklineChar = { fg = c.nontext },
    IndentBlanklineContextChar = { fg = c.comment },
    IblIndent = { link = "IndentBlanklineChar" },
    IblScope = { link = "IndentBlanklineContextChar" },

    -- Which-key
    WhichKey = { fg = c.cyan },
    WhichKeyGroup = { link = "WhichKey" },
    WhichKeyDesc = { fg = c.fg },
    WhichKeySeparator = { fg = c.comment },

    -- Lazy.nvim
    LazyH1 = { fg = c.black, bg = c.cyan, bold = true },
    LazyButton = { fg = c.fg, bg = c.selection },
    LazyButtonActive = { fg = c.black, bg = c.yellow },
    LazySpecial = { fg = c.cyan },

    -- Mason
    MasonHeader = { link = "LazyH1" },
    MasonHighlight = { link = "LazySpecial" },
    MasonHighlightBlock = { fg = c.black, bg = c.cyan },
    MasonHighlightBlockBold = { link = "LazyH1" },
    MasonMuted = { fg = c.comment },
    MasonMutedBlock = { link = "Visual" },

    -- Neogit
    NeogitBranch = { fg = c.blue, bold = true },
    NeogitRemote = { fg = c.cyan },
    NeogitObjectId = { fg = c.orange },
    NeogitGraphAuthor = { fg = c.yellow },
    NeogitTagName = { fg = c.yellow },
    NeogitTagDistance = { fg = c.yellow },
    NeogitCursorLine = { bg = c.selection },
    NeogitCommitViewHeader = { fg = c.black, bg = c.orange },
    NeogitActiveItem = { fg = c.black, bg = c.orange, bold = true },
    -- Commit popup flags
    NeogitPopupSwitchEnabled = { fg = c.orange },
    NeogitPopupSwitchDisabled = { fg = c.comment },
    -- Graph colors
    NeogitGraphRed = { fg = c.red },
    NeogitGraphWhite = { fg = c.fg },
    NeogitGraphYellow = { fg = c.yellow },
    NeogitGraphGreen = { fg = c.green },
    NeogitGraphCyan = { fg = c.cyan },
    NeogitGraphBlue = { fg = c.blue },
    NeogitGraphPurple = { fg = c.magenta },
    NeogitGraphGray = { fg = c.comment },
    NeogitGraphOrange = { fg = c.orange },

    -- Rainbow Delimiters
    RainbowDelimiterRed = { fg = c.red },
    RainbowDelimiterYellow = { fg = c.yellow },
    RainbowDelimiterBlue = { fg = c.blue },
    RainbowDelimiterOrange = { fg = c.orange },
    RainbowDelimiterGreen = { fg = c.green },
    RainbowDelimiterViolet = { fg = c.magenta },
    RainbowDelimiterCyan = { fg = c.cyan },
  }
end

return M
