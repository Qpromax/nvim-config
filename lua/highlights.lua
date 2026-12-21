-- 使用 Neovim 0.13 原生 vim.hl.priorities：
-- 语义 Token (130) 高于 Treesitter (100)，低于诊断 (150)，避免遮盖错误波浪线
vim.hl.priorities.semantic_tokens = 130

-- Catppuccin Mocha 调色板（与 Neovim 0.13 内置 catppuccin 主题一致）
local p = {
    rosewater = "#f5e0dc",
    flamingo  = "#f2cdcd",
    pink      = "#f5c2e7",
    mauve     = "#cba6f7",
    red       = "#f38ba8",
    maroon    = "#eba0ac",
    peach     = "#fab387",
    yellow    = "#f9e2af",
    green     = "#a6e3a1",
    teal      = "#94e2d5",
    sky       = "#89dceb",
    sapphire  = "#74c7ec",
    blue      = "#89b4fa",
    lavender  = "#b4befe",
    text      = "#cdd6f4",
    subtext1  = "#bac2de",
    subtext0  = "#a6adc8",
    overlay2  = "#9399b2",
    overlay1  = "#7f849c",
    overlay0  = "#6c7086",
    surface2  = "#585b70",
    surface1  = "#45475a",
    surface0  = "#313244",
    base      = "#1e1e2e",
    mantle    = "#181825",
    crust     = "#11111b",
}

local function apply_highlights()
    local set = function(name, opts)
        vim.api.nvim_set_hl(0, name, opts)
    end

    -- 基础背景与透明效果
    set("Normal", { fg = p.text, bg = "none" })
    set("NormalNC", { fg = p.subtext1, bg = "none" })
    set("LineNr", { fg = p.surface2, bg = "none" })
    set("SignColumn", { fg = p.surface2, bg = "none" })
    set("FoldColumn", { fg = p.overlay0, bg = "none" })
    set("EndOfBuffer", { fg = p.surface0, bg = "none" })
    set("WinSeparator", { fg = p.surface0, bg = "none" })

    -- 光标行、浮窗、补全菜单与编辑器 UI
    set("CursorLine", { bg = "#2a2b3c" })
    set("CursorLineNr", { fg = p.lavender, bold = true })
    set("ColorColumn", { bg = p.mantle })
    set("Visual", { bg = p.surface1 })
    set("VisualNOS", { bg = p.surface1, bold = true })
    set("MatchParen", { fg = p.peach, bg = p.surface1, bold = true })
    set("NormalFloat", { fg = p.text, bg = p.mantle })
    set("FloatBorder", { fg = p.blue, bg = p.mantle })
    set("FloatTitle", { fg = p.blue, bg = p.mantle, bold = true })
    set("Pmenu", { fg = p.subtext0, bg = p.mantle })
    set("PmenuSel", { fg = p.text, bg = p.surface0, bold = true })
    set("PmenuMatch", { fg = p.blue, bold = true })
    set("PmenuMatchSel", { fg = p.peach, bold = true })
    set("PmenuSbar", { bg = p.surface0 })
    set("PmenuThumb", { bg = p.overlay0 })
    set("BlinkCmpGhostText", { fg = p.overlay0, italic = true })
    set("BlinkCmpSource", { fg = p.overlay1, italic = true })
    set("Folded", { fg = p.blue, bg = p.surface0, italic = true })
    set("WinBar", { fg = p.subtext0, bg = "none" })
    set("WinBarNC", { fg = p.overlay0, bg = "none" })
    set("WinBarScope", { fg = p.blue, bg = "none", bold = true })
    set("WinBarSep", { fg = p.surface2, bg = "none" })
    set("NonText", { fg = p.surface1 })
    set("Whitespace", { fg = p.surface0 })
    set("SpecialKey", { fg = p.surface2 })
    set("YankHighlight", { fg = p.yellow, bg = p.surface1, bold = true })

    -- 搜索与替换高亮
    set("Search", { fg = p.text, bg = "#3e5767" })
    set("IncSearch", { fg = p.base, bg = p.maroon, bold = true })
    set("CurSearch", { fg = p.base, bg = p.yellow, bold = true })
    set("Substitute", { fg = p.base, bg = p.red, bold = true })

    -- Diff 增强
    set("Added", { fg = p.green })
    set("Changed", { fg = p.blue })
    set("Removed", { fg = p.red })
    set("DiffAdd", { bg = "#283635" })
    set("DiffChange", { bg = "#252c3e" })
    set("DiffDelete", { bg = "#3c2732" })
    set("DiffText", { bg = "#364668", bold = true })

    -- 诊断高亮（覆盖内置 catppuccin.vim 的刺眼原生色）
    set("DiagnosticError", { fg = p.red })
    set("DiagnosticWarn", { fg = p.yellow })
    set("DiagnosticInfo", { fg = p.sky })
    set("DiagnosticHint", { fg = p.teal })
    set("DiagnosticOk", { fg = p.green })

    set("DiagnosticUnderlineError", { undercurl = true, sp = p.red })
    set("DiagnosticUnderlineWarn", { undercurl = true, sp = p.yellow })
    set("DiagnosticUnderlineInfo", { undercurl = true, sp = p.sky })
    set("DiagnosticUnderlineHint", { undercurl = true, sp = p.teal })
    set("DiagnosticUnderlineOk", { undercurl = true, sp = p.green })

    set("DiagnosticVirtualTextError", { fg = p.red, bg = "#31232f", italic = true })
    set("DiagnosticVirtualTextWarn", { fg = p.yellow, bg = "#322e2b", italic = true })
    set("DiagnosticVirtualTextInfo", { fg = p.sky, bg = "#222e36", italic = true })
    set("DiagnosticVirtualTextHint", { fg = p.teal, bg = "#233033", italic = true })
    set("DiagnosticVirtualTextOk", { fg = p.green, bg = "#24302a", italic = true })

    set("DiagnosticVirtualLinesError", { fg = p.red, bg = "#2a1e28", italic = true })
    set("DiagnosticVirtualLinesWarn", { fg = p.yellow, bg = "#2b2725", italic = true })
    set("DiagnosticVirtualLinesInfo", { fg = p.sky, bg = "#1e272e", italic = true })
    set("DiagnosticVirtualLinesHint", { fg = p.teal, bg = "#1e282b", italic = true })
    set("DiagnosticVirtualLinesOk", { fg = p.green, bg = "#1f2924", italic = true })

    set("DiagnosticSignError", { fg = p.red, bg = "none", bold = true })
    set("DiagnosticSignWarn", { fg = p.yellow, bg = "none", bold = true })
    set("DiagnosticSignInfo", { fg = p.sky, bg = "none" })
    set("DiagnosticSignHint", { fg = p.teal, bg = "none" })
    set("DiagnosticSignOk", { fg = p.green, bg = "none" })

    set("DiagnosticUnnecessary", { fg = p.overlay0, italic = true })
    set("DiagnosticDeprecated", { fg = p.overlay1, strikethrough = true, sp = p.red })

    -- LSP 交互高亮（区分 Read / Write 引用，弱化 InlayHint 与 CodeLens）
    set("LspReferenceText", { bg = "#36384a" })
    set("LspReferenceRead", { bg = "#313b4a" })
    set("LspReferenceWrite", { bg = "#4a3843", underline = true, sp = p.red })
    set("LspInlayHint", { fg = p.overlay0, bg = "#232533", italic = true })
    set("LspCodeLens", { fg = p.overlay0, italic = true })
    set("LspSignatureActiveParameter", { fg = p.peach, bg = p.surface1, bold = true })

    -- Treesitter 语法层次增强
    set("Comment", { fg = p.overlay2, italic = true })
    set("@comment", { link = "Comment" })
    set("@comment.documentation", { fg = p.subtext0, italic = true })
    set("@comment.todo", { fg = p.base, bg = p.blue, bold = true })
    set("@comment.note", { fg = p.base, bg = p.teal, bold = true })
    set("@comment.warning", { fg = p.base, bg = p.yellow, bold = true })
    set("@comment.error", { fg = p.base, bg = p.red, bold = true })

    set("@variable", { fg = p.text })
    set("@variable.builtin", { fg = p.red, italic = true })
    set("@variable.parameter", { fg = p.maroon })
    set("@variable.member", { fg = p.lavender })
    set("@property", { fg = p.lavender })

    set("@constant", { fg = p.peach })
    set("@constant.builtin", { fg = p.peach, bold = true })
    set("@module", { fg = p.mauve })
    set("@type", { fg = p.yellow })
    set("@type.builtin", { fg = p.yellow, italic = true })
    set("@constructor", { fg = p.sapphire })

    set("@function", { fg = p.blue })
    set("@function.call", { fg = p.blue })
    set("@function.method", { fg = p.blue })
    set("@function.method.call", { fg = p.blue })
    set("@function.builtin", { fg = p.sapphire })
    set("@function.macro", { fg = p.red, bold = true })

    set("@keyword", { fg = p.mauve })
    set("@keyword.function", { fg = p.mauve, italic = true })
    set("@keyword.return", { fg = p.mauve, bold = true })
    set("@keyword.conditional", { fg = p.mauve })
    set("@keyword.repeat", { fg = p.mauve })
    set("@keyword.exception", { fg = p.red })
    set("@keyword.operator", { fg = p.sky })

    set("@operator", { fg = p.sky })
    set("@punctuation.delimiter", { fg = p.overlay2 })
    set("@punctuation.bracket", { fg = p.subtext0 })
    set("@punctuation.special", { fg = p.pink })

    set("@string", { fg = p.green })
    set("@string.escape", { fg = p.pink, bold = true })
    set("@string.regexp", { fg = p.peach })
    set("@character", { fg = p.teal })
    set("@number", { fg = p.peach })
    set("@boolean", { fg = p.peach, bold = true })

    -- Markdown / 文档标记增强
    set("@markup.heading.1", { fg = p.red, bold = true })
    set("@markup.heading.2", { fg = p.peach, bold = true })
    set("@markup.heading.3", { fg = p.yellow, bold = true })
    set("@markup.heading.4", { fg = p.green, bold = true })
    set("@markup.heading.5", { fg = p.sapphire, bold = true })
    set("@markup.heading.6", { fg = p.lavender, bold = true })
    set("@markup.strong", { fg = p.text, bold = true })
    set("@markup.italic", { fg = p.text, italic = true })
    set("@markup.raw", { fg = p.green, bg = p.surface0 })
    set("@markup.link", { fg = p.blue, underline = true })
    set("@markup.list", { fg = p.teal })

    -- LSP Semantic Tokens（针对 Rust rust_analyzer 与 C++ clice 强化）
    -- 清空通用 variable 覆盖，保留 Treesitter 对 self / const / builtin 的细分颜色
    set("@lsp.type.variable", {})
    set("@lsp.type.property", { fg = p.lavender })
    set("@lsp.type.parameter", { fg = p.maroon })
    set("@lsp.type.macro", { fg = p.red, bold = true })
    set("@lsp.type.namespace", { fg = p.mauve })
    set("@lsp.type.enumMember", { fg = p.peach })
    set("@lsp.type.struct", { fg = p.yellow })
    set("@lsp.type.enum", { fg = p.yellow })
    set("@lsp.type.interface", { fg = p.teal, italic = true })
    set("@lsp.type.class", { fg = p.yellow })
    set("@lsp.type.concept", { fg = p.teal, italic = true })
    set("@lsp.type.typeParameter", { fg = p.rosewater, italic = true })
    set("@lsp.type.builtinType", { fg = p.yellow, italic = true })
    set("@lsp.type.lifetime", { fg = p.pink, italic = true })
    set("@lsp.type.formatSpecifier", { fg = p.pink, bold = true })
    set("@lsp.type.selfKeyword", { fg = p.red, italic = true })
    set("@lsp.type.selfTypeKeyword", { fg = p.yellow, bold = true })
    set("@lsp.type.decorator", { fg = p.peach })
    set("@lsp.type.derive", { fg = p.teal })

    -- 语义修饰符：仅保留属性叠加，避免冲掉基础前景色
    set("@lsp.mod.unused", { link = "DiagnosticUnnecessary" })
    set("@lsp.mod.deprecated", { strikethrough = true, sp = p.red })
    set("@lsp.mod.readonly", { italic = true })
    set("@lsp.mod.async", { italic = true })
    set("@lsp.mod.unsafe", { undercurl = true, sp = p.red })
    set("@lsp.mod.static", { bold = true })
    set("@lsp.mod.abstract", { italic = true })
    set("@lsp.mod.virtual", { italic = true })
    set("@lsp.mod.deduced", { italic = true })

    -- 组合语义修饰符（精准作用，避免误伤方法调用名）
    set("@lsp.typemod.variable.readonly", { italic = true })
    set("@lsp.typemod.variable.mutable", { underline = true, sp = p.peach })
    set("@lsp.typemod.variable.static", { bold = true, italic = true })
    set("@lsp.typemod.parameter.declaration", { underline = true, sp = p.blue })
    set("@lsp.typemod.parameter.mutable", { underline = true, sp = p.peach })
    set("@lsp.typemod.property.mutable", { underline = true, sp = p.peach })
    set("@lsp.typemod.selfKeyword.mutable", { fg = p.red, italic = true, underline = true, sp = p.peach })
    set("@lsp.typemod.function.unsafe", { fg = p.red, undercurl = true, sp = p.red })
    set("@lsp.typemod.method.unsafe", { fg = p.red, undercurl = true, sp = p.red })
    set("@lsp.typemod.function.async", { fg = p.blue, italic = true })
    set("@lsp.typemod.method.async", { fg = p.blue, italic = true })
    set("@lsp.typemod.method.consuming", { italic = true })
    set("@lsp.typemod.operator.controlFlow", { fg = p.mauve, bold = true })
    set("@lsp.typemod.keyword.controlFlow", { fg = p.mauve, bold = true })
    set("@lsp.typemod.comment.documentation", { fg = p.subtext0, italic = true })
end

local hl_group = vim.api.nvim_create_augroup("CustomHighlights", { clear = true })

-- 以后切换主题时自动重新覆盖
vim.api.nvim_create_autocmd("ColorScheme", {
    group = hl_group,
    callback = apply_highlights,
})

-- 启用 Neovim 0.13 内置 catppuccin 主题（零插件），并触发 apply_highlights
vim.cmd.colorscheme("catppuccin")
