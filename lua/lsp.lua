-- 启用语言服务器
vim.lsp.enable({
    "clice",
    "rust_analyzer"
})

-- 诊断视觉配置：
-- 非光标行保持紧凑行尾 virtual_text；光标停在某行时自动展开精准指向出错列的 virtual_lines
local all_virtual_lines = false

local function apply_diagnostic_config()
    vim.diagnostic.config({
        severity_sort = true,
        underline = true,
        signs = true,
        virtual_text = not all_virtual_lines and {
            current_line = false,
            spacing = 2,
            prefix = "●",
            source = "if_many",
        } or false,
        virtual_lines = all_virtual_lines and {
            source = "if_many",
        } or {
            current_line = true,
            source = "if_many",
        },
        float = {
            border = "rounded",
            source = "if_many",
            focusable = true,
        },
        jump = {
            wrap = true,
        },
    })
end

apply_diagnostic_config()

-- 启用 Neovim 原生 LSP Inlay Hints 与虚拟色块预览（零插件）
vim.lsp.inlay_hint.enable(true)
vim.lsp.document_color.enable(true, nil, { style = "virtual" })

-- 开关快捷键：Inlay Hints / CodeLens / 全局诊断 Virtual Lines
vim.keymap.set("n", "<leader>ih", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle LSP inlay hints" })

vim.keymap.set("n", "<leader>cl", function()
    vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled())
end, { desc = "Toggle LSP codelens" })

vim.keymap.set("n", "<leader>vl", function()
    all_virtual_lines = not all_virtual_lines
    apply_diagnostic_config()
    vim.notify("Diagnostic virtual_lines: " .. (all_virtual_lines and "ALL" or "CURRENT LINE"), vim.log.levels.INFO)
end, { desc = "Toggle diagnostic virtual_lines mode" })

-- 诊断查看与按错误级别跳转（补充原生 [d / ]d）
vim.keymap.set("n", "<leader>d", function()
    vim.diagnostic.open_float({ border = "rounded", source = "if_many", focusable = true })
end, { desc = "Show line diagnostics float" })
vim.keymap.set("n", "<leader>dq", vim.diagnostic.setqflist, { desc = "Send diagnostics to quickfix" })
vim.keymap.set("n", "<leader>dl", vim.diagnostic.setloclist, { desc = "Send buffer diagnostics to loclist" })
vim.keymap.set("n", "[e", function()
    vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
end, { desc = "Previous error diagnostic" })
vim.keymap.set("n", "]e", function()
    vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
end, { desc = "Next error diagnostic" })

local ref_group = vim.api.nvim_create_augroup("NativeLspDocumentHighlight", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
    group = ref_group,
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if not client then
            return
        end

        -- 缓冲区专属交互快捷键（保留 Neovim 0.13 原生 grn/gra/grr/gri/grt/grx/gO）
        local hover_opts = { border = "rounded", max_width = 88, max_height = 24 }
        local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
        end

        map("n", "K", function() vim.lsp.buf.hover(hover_opts) end, "LSP hover info")
        map("n", "gh", function() vim.lsp.buf.hover(hover_opts) end, "LSP hover info")
        map("n", "<leader>sh", function()
            vim.lsp.buf.signature_help({ border = "rounded", max_width = 88 })
        end, "LSP signature help")
        map("n", "gd", vim.lsp.buf.definition, "Go to definition")
        map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
        map("n", "<leader>ca", vim.lsp.buf.code_action, "LSP code action")
        map("v", "<leader>ca", vim.lsp.buf.code_action, "LSP code action (selection)")
        map("n", "<leader>rn", vim.lsp.buf.rename, "LSP rename symbol")
        map({ "n", "v" }, "<leader>fm", function()
            vim.lsp.buf.format({ async = true })
        end, "LSP format buffer/selection")
        map("n", "<leader>ci", vim.lsp.buf.incoming_calls, "LSP incoming calls")
        map("n", "<leader>co", vim.lsp.buf.outgoing_calls, "LSP outgoing calls")

        -- LSP 折叠能力优先于 Treesitter 折叠
        if client:supports_method("textDocument/foldingRange") then
            local win = vim.api.nvim_get_current_win()
            if vim.api.nvim_win_get_buf(win) == ev.buf then
                vim.wo[win].foldmethod = "expr"
                vim.wo[win].foldexpr = "v:lua.vim.lsp.foldexpr()"
            end
        end

        if not client:supports_method("textDocument/documentHighlight") then
            return
        end

        vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
            group = ref_group,
            buffer = ev.buf,
            callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
            group = ref_group,
            buffer = ev.buf,
            callback = vim.lsp.buf.clear_references,
        })
    end,
})
