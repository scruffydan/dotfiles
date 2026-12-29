local M = {}

local c = require("submonokai.palette")

M.setup = function(opts)
  local function opaque(color)
    if not opts.transparent then
      return color
    end
  end

  -- Groups missing here use Neovim's default links, such as @comment -> Comment.
  return {
    -- Editor UI
    Normal = { fg = c.fg, bg = opaque(c.bg) },
    NormalNC = { bg = c.black },  -- Dimmed background for inactive windows
    NormalFloat = { link = "Normal" },
    Cursor = { fg = c.bg, bg = c.fg },
    CursorLine = { bg = c.cursorline },
    CursorLineNr = { fg = c.yellow, bg = opaque(c.black) },
    CursorColumn = { link = "CursorLine" },
    ColorColumn = { bg = c.cursorline }, -- Not linked, so it stays put when CursorLine dims
    LineNr = { fg = c.comment, bg = opaque(c.black) },
    SignColumn = { bg = opaque(c.black) },
    WinSeparator = { fg = c.orange },
    Folded = { fg = c.comment, bg = c.cursorline },
    FoldColumn = { fg = c.comment, bg = opaque(c.black) },
    NonText = { fg = c.selection },
    SpecialKey = { fg = c.orange },
    EndOfBuffer = { fg = c.bg },

    -- Search
    Search = { fg = c.black, bg = c.yellow },
    CurSearch = { fg = c.black, bg = c.orange },

    -- Yank highlight
    YankHighlight = { fg = c.black, bg = c.yellow },

    -- Selection
    Visual = { bg = c.selection },

    -- Popup menu
    Pmenu = { fg = c.fg, bg = c.sidebar },
    PmenuSel = { fg = c.fg, bg = c.selection },
    PmenuThumb = { bg = c.selection },
    PmenuKind = { fg = c.cyan },
    PmenuExtra = { fg = c.comment },
    PmenuMatch = { fg = c.yellow, bold = true },

    -- Status/Tab line
    StatusLine = { fg = c.fg, bg = c.sidebar },
    StatusLineNC = { fg = c.comment, bg = c.sidebar },
    TabLineSel = { fg = c.fg, bg = c.bg },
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
    DiffAdd = { bg = c.diff_add },
    DiffChange = { bg = c.diff_change },
    DiffDelete = { fg = c.red, bg = c.diff_delete },
    DiffText = { bg = c.diff_text },
    Added = { fg = c.yellow },
    Changed = { fg = c.orange },
    Removed = { fg = c.red },
    diffFile = { fg = c.cyan },
    diffNewFile = { link = "Added" },
    diffOldFile = { link = "Removed" },

    -- Misc
    Directory = { fg = c.cyan },
    Title = { fg = c.red, bold = true },
    Conceal = { fg = c.comment },
    FloatBorder = { fg = c.grey },

    -- QuickFix/Location Lists
    QuickFixLine = { bg = c.selection },
    qfLineNr = { fg = c.yellow },

    -- Window/Buffer Management
    WinBar = { link = "Normal" },
    WinBarNC = { fg = c.comment, bg = c.black },

    -- Syntax
    Comment = { fg = c.comment, italic = opts.italic_comments },
    Constant = { fg = c.cyan },
    String = { fg = c.yellow },
    Character = { link = "String" },
    Number = { fg = c.blue },
    Identifier = { fg = c.fg },
    Function = { fg = c.yellow },
    Statement = { fg = c.red },
    Label = { fg = c.blue },
    Operator = { fg = c.magenta },
    Keyword = { fg = c.cyan },
    Exception = { fg = c.magenta },
    PreProc = { fg = c.cyan },
    Type = { fg = c.orange },
    StorageClass = { link = "Keyword" },
    Structure = { fg = c.fg },
    Typedef = { link = "Keyword" },
    Special = { fg = c.magenta },
    SpecialChar = { fg = c.orange },
    Delimiter = { fg = c.fg },
    SpecialComment = { link = "Comment" },
    Debug = { fg = c.red },
    Ignore = { link = "Comment" },
    Error = { fg = c.red },
    Todo = { fg = c.orange, bold = true },

    -- Go syntax without Tree-sitter
    goImport = { link = "Include" },

    -- Tree-sitter highlights
    ["@punctuation.special"] = { link = "Delimiter" },

    ["@constant.builtin"] = { link = "@constant" },
    ["@string.documentation"] = { fg = c.comment },

    ["@function.builtin"] = { fg = c.cyan },
    ["@constructor"] = { fg = c.cyan },

    ["@keyword.operator"] = { fg = c.red },
    ["@keyword.return"] = { link = "Statement" },
    ["@keyword.conditional"] = { link = "Conditional" },
    ["@keyword.repeat"] = { link = "Repeat" },
    ["@keyword.exception"] = { link = "Exception" },

    ["@type.builtin"] = { link = "@type" },
    ["@module"] = { fg = c.yellow },
    ["@attribute"] = { fg = c.yellow },
    ["@attribute.builtin"] = { link = "@attribute" },

    ["@variable"] = { link = "Identifier" },
    ["@variable.builtin"] = { fg = c.red },
    ["@variable.parameter"] = { fg = c.orange },
    ["@variable.parameter.builtin"] = { link = "@variable.parameter" },

    -- Markup
    ["@markup.heading"] = { fg = c.orange, bold = true },
    ["@markup.link"] = { fg = c.cyan, underline = true },
    ["@markup.link.label"] = { fg = c.cyan },
    ["@markup.list"] = { fg = c.red },
    ["@markup.list.checked"] = { fg = c.yellow },
    ["@markup.list.unchecked"] = { fg = c.comment },
    ["@markup.quote"] = { fg = c.comment, italic = true },
    ["@markup.raw"] = { fg = c.yellow },

    ["@tag.attribute"] = { fg = c.yellow },
    ["@tag.delimiter"] = { link = "Delimiter" },

    -- Language-specific Tree-sitter highlights
    -- Python
    ["@attribute.python"] = { fg = c.yellow, italic = true },
    ["@attribute.builtin.python"] = { link = "@attribute.python" },

    -- Lua
    ["@keyword.luadoc"] = { fg = c.magenta, italic = true },

    -- JSON/JSONC
    ["@label.json"] = { fg = c.red },
    ["@label.jsonc"] = { link = "@label.json" },

    -- Imports and async
    ["@keyword.import"] = { link = "Include" },
    ["@keyword.coroutine"] = { fg = c.red },

    -- Additional Tree-sitter groups
    ["@character.special"] = { link = "Special" },

    -- LSP Semantic tokens
    -- Left to Tree-sitter, which tells if from return and constants or self from plain variables
    ["@lsp.type.keyword"] = {},
    ["@lsp.type.variable"] = {},

    ["@lsp.type.modifier"] = { fg = c.cyan },
    ["@lsp.type.boolean"] = { link = "Boolean" },
    ["@lsp.type.formatSpecifier"] = { link = "SpecialChar" },
    ["@lsp.type.escapeSequence"] = { link = "@string.escape" },
    ["@lsp.type.label"] = { link = "@label" },
    ["@lsp.type.selfKeyword"] = { link = "@variable.builtin" },
    ["@lsp.type.selfParameter"] = { link = "@variable.builtin" },

    -- LSP Modifiers
    ["@lsp.mod.mutable"] = { underline = true },
    ["@lsp.mod.unsafe"] = { fg = c.red, bold = true },

    -- Type-Modifier Combinations (for built-in/standard library items)
    ["@lsp.typemod.function.defaultLibrary"] = { fg = c.cyan },
    ["@lsp.typemod.method.defaultLibrary"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.defaultLibrary"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.readonly"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.constant"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.property.readonly"] = { link = "@lsp.typemod.function.defaultLibrary" },

    -- Language-specific semantic tokens
    ["@lsp.typemod.function.builtin"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.variable.static"] = { link = "@lsp.typemod.function.defaultLibrary" },
    ["@lsp.typemod.method.static"] = { link = "@lsp.typemod.function.defaultLibrary" },

    -- LSP References and Signatures
    LspReferenceText = { bg = c.selection, underline = true },
    LspInlayHint = { fg = c.comment, italic = true },
    LspCodeLens = { link = "LspInlayHint" },

    -- Diagnostics
    DiagnosticError = { fg = c.red },
    DiagnosticWarn = { fg = c.orange },
    DiagnosticInfo = { fg = c.cyan },
    DiagnosticHint = { fg = c.blue },
    DiagnosticOk = { fg = c.yellow },
    DiagnosticUnderlineError = { undercurl = true, sp = c.red },
    DiagnosticUnderlineWarn = { undercurl = true, sp = c.orange },
    DiagnosticUnderlineInfo = { undercurl = true, sp = c.cyan },
    DiagnosticUnderlineHint = { undercurl = true, sp = c.blue },
    DiagnosticUnderlineOk = { undercurl = true, sp = c.yellow },
    DiagnosticUnnecessary = { undercurl = true, sp = c.comment, italic = true },

    -- Git Signs
    GitSignsAdd = { fg = c.yellow },
    GitSignsChange = { fg = c.orange },
    GitSignsDelete = { fg = c.red },
    GitSignsCurrentLineBlame = { fg = c.comment },

    -- NvimTree
    NvimTreeNormal = { fg = c.fg, bg = opaque(c.sidebar) },
    NvimTreeRootFolder = { fg = c.magenta, bold = true },
    NvimTreeGitDirtyIcon = { fg = c.orange },
    NvimTreeGitNewIcon = { fg = c.yellow },
    NvimTreeFolderIcon = { fg = c.cyan },
    NvimTreeIndentMarker = { fg = c.selection },
    NvimTreeEmptyFolderName = { fg = c.comment },
    NvimTreeFolderName = { fg = c.fg },
    NvimTreeSpecialFile = { fg = c.cyan, underline = true },
    NvimTreeOpenedFolderName = { link = "NvimTreeFolderName" },
    NvimTreeCursorLine = { link = "Visual" },
    NvimTreeWinSeparator = { fg = c.sidebar, bg = opaque(c.sidebar) },

    -- Telescope
    TelescopeBorder = { fg = c.grey },
    TelescopePromptPrefix = { fg = c.magenta },
    TelescopeSelectionCaret = { link = "TelescopePromptPrefix" },
    TelescopeMatching = { fg = c.yellow, bold = true },

    -- Snacks (its diffs use DiffChange for unchanged lines)
    SnacksDiffContext = { link = "Normal" },
    SnacksDiffContextLineNr = { link = "LineNr" },

    -- nvim-cmp (it gives CmpItemAbbr the Pmenu text color)
    CmpItemAbbrMatch = { fg = c.yellow, bold = true },
    CmpItemAbbrMatchFuzzy = { link = "CmpItemAbbrMatch" },
    CmpItemKind = { fg = c.cyan },
    CmpItemMenu = { fg = c.comment },
    CmpItemKindMethod = { fg = c.yellow },
    CmpItemKindFunction = { link = "CmpItemKindMethod" },
    CmpItemKindVariable = { link = "CmpItemAbbr" },
    CmpItemKindModule = { link = "CmpItemAbbr" },
    CmpItemKindProperty = { link = "CmpItemAbbr" },
    CmpItemKindText = { link = "CmpItemAbbr" },
    CmpItemKindSnippet = { fg = c.orange },

    -- blink.cmp (its other groups follow the Pmenu groups)
    BlinkCmpLabelMatch = { link = "PmenuMatch" },

    -- Indent Blankline
    IblScope = { fg = c.comment },

    -- Which-key
    WhichKey = { fg = c.cyan },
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
    NeogitPopupSwitchDisabled = { fg = c.comment },
    -- Graph colors
    NeogitGraphWhite = { fg = c.fg },
    NeogitGraphYellow = { fg = c.yellow },
    NeogitGraphGreen = { fg = c.green },
    NeogitGraphCyan = { fg = c.cyan },
    NeogitGraphBlue = { fg = c.blue },
    NeogitGraphPurple = { fg = c.magenta },
    NeogitGraphGray = { fg = c.comment },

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
