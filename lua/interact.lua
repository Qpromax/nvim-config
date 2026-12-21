-- 零插件代码交互增强：
-- 1. 鼠标悬停显示诊断 / LSP 类型与文档（<leader>mh 开关）
-- 2. 光标停留自动悬停（<leader>th 开关，默认关闭避免弹窗打扰）
-- 3. 基于内置 Treesitter 的 WinBar 作用域面包屑（struct/impl/namespace/fn）
-- 4. 快速查看当前代码块定义头（<leader>sc）

local M = {}

local mouse_hover_enabled = true
local cursor_hover_enabled = false
local hover_timer = vim.uv.new_timer()
local hover_win = nil
local last_hover_key = nil
local hover_req_id = 0

local severity_meta = {
    [vim.diagnostic.severity.ERROR] = { label = "ERROR", hl = "DiagnosticError" },
    [vim.diagnostic.severity.WARN]  = { label = "WARN",  hl = "DiagnosticWarn" },
    [vim.diagnostic.severity.INFO]  = { label = "INFO",  hl = "DiagnosticInfo" },
    [vim.diagnostic.severity.HINT]  = { label = "HINT",  hl = "DiagnosticHint" },
}

local function close_hover_win()
    if hover_win and vim.api.nvim_win_is_valid(hover_win) then
        pcall(vim.api.nvim_win_close, hover_win, true)
    end
    hover_win = nil
end

local function is_normal_window(winid)
    if not winid or winid == 0 or not vim.api.nvim_win_is_valid(winid) then
        return false
    end
    if vim.api.nvim_win_get_config(winid).relative ~= "" then
        return false
    end
    local bufnr = vim.api.nvim_win_get_buf(winid)
    return vim.bo[bufnr].buftype == ""
end

local function has_floating_popup()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        if win ~= hover_win and vim.api.nvim_win_is_valid(win) then
            if vim.api.nvim_win_get_config(win).relative ~= "" then
                return true
            end
        end
    end
    return false
end

local function show_diagnostic_hover(diags)
    local lines = {}
    local highlights = {}

    for i, d in ipairs(diags) do
        local meta = severity_meta[d.severity] or { label = "INFO", hl = "DiagnosticInfo" }
        local header = string.format("[%s]%s", meta.label, d.source and (" " .. d.source) or "")
        table.insert(lines, header)
        table.insert(highlights, { #lines - 1, 0, #header, meta.hl })

        for msg_line in vim.gsplit(d.message, "\n", { plain = true }) do
            table.insert(lines, "  " .. msg_line)
        end
        if i < #diags then
            table.insert(lines, "")
        end
    end

    local max_w = 0
    for _, l in ipairs(lines) do
        max_w = math.max(max_w, vim.fn.strdisplaywidth(l))
    end
    local width = math.min(math.max(max_w, 12), 84)
    local height = math.min(#lines, 18)

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].modifiable = false

    local ns = vim.api.nvim_create_namespace("MouseDiagHover")
    for _, h in ipairs(highlights) do
        vim.api.nvim_buf_set_extmark(buf, ns, h[1], h[2], {
            end_col = h[3],
            hl_group = h[4],
        })
    end

    close_hover_win()
    local opts = vim.lsp.util.make_floating_popup_options(width, height, {
        relative = "mouse",
        border = "rounded",
        wrap = true,
        focusable = false,
    })
    opts.focusable = false
    opts.zindex = 45
    hover_win = vim.api.nvim_open_win(buf, false, opts)
    vim.wo[hover_win].wrap = true
    vim.wo[hover_win].conceallevel = 2
end

local function diagnostics_at(bufnr, row, col)
    local result = {}
    for _, d in ipairs(vim.diagnostic.get(bufnr, { lnum = row })) do
        local start_col = d.col or 0
        local end_col = d.end_col or (start_col + 1)
        if col >= start_col and col <= math.max(end_col, start_col + 1) then
            table.insert(result, d)
        end
    end
    table.sort(result, function(a, b)
        return (a.severity or 9) < (b.severity or 9)
    end)
    return result
end

local function trigger_mouse_hover()
    if not mouse_hover_enabled then
        return
    end
    if vim.fn.mode() ~= "n" then
        return
    end
    if has_floating_popup() then
        return
    end

    local pos = vim.fn.getmousepos()
    if not is_normal_window(pos.winid) then
        close_hover_win()
        last_hover_key = nil
        return
    end

    local bufnr = vim.api.nvim_win_get_buf(pos.winid)
    local line_count = vim.api.nvim_buf_line_count(bufnr)
    if pos.line < 1 or pos.line > line_count or pos.column < 1 then
        close_hover_win()
        last_hover_key = nil
        return
    end

    local row = pos.line - 1
    local col = pos.column - 1
    local line_text = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1] or ""
    if col >= #line_text then
        close_hover_win()
        last_hover_key = nil
        return
    end

    local ch = line_text:sub(col + 1, col + 1)
    if ch == "" or ch:match("%s") then
        close_hover_win()
        last_hover_key = nil
        return
    end

    local key = string.format("%d:%d:%d", bufnr, row, col)
    if key == last_hover_key and hover_win and vim.api.nvim_win_is_valid(hover_win) then
        return
    end
    last_hover_key = key

    -- 优先显示鼠标下方精确位置的错误/警告标注
    local diags = diagnostics_at(bufnr, row, col)
    if #diags > 0 then
        show_diagnostic_hover(diags)
        return
    end

    -- 否则请求 LSP textDocument/hover
    local clients = vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/hover" })
    if #clients == 0 then
        close_hover_win()
        return
    end

    hover_req_id = hover_req_id + 1
    local my_req_id = hover_req_id

    local params_fn = function(client)
        return {
            textDocument = vim.lsp.util.make_text_document_params(bufnr),
            position = {
                line = row,
                character = vim.str_utfindex(line_text, client.offset_encoding or "utf-16", col),
            },
        }
    end

    vim.lsp.buf_request_all(bufnr, "textDocument/hover", params_fn, function(results)
        if my_req_id ~= hover_req_id or not mouse_hover_enabled or vim.fn.mode() ~= "n" then
            return
        end
        if has_floating_popup() then
            return
        end

        local markdown_lines = {}
        for _, resp in pairs(results or {}) do
            local res = resp.result
            if res and res.contents then
                local chunk = vim.lsp.util.convert_input_to_markdown_lines(res.contents)
                if #chunk > 0 then
                    if #markdown_lines > 0 then
                        table.insert(markdown_lines, "---")
                    end
                    vim.list_extend(markdown_lines, chunk)
                end
            end
        end

        -- 去除首尾空行
        while #markdown_lines > 0 and markdown_lines[1]:match("^%s*$") do
            table.remove(markdown_lines, 1)
        end
        while #markdown_lines > 0 and markdown_lines[#markdown_lines]:match("^%s*$") do
            table.remove(markdown_lines)
        end

        if #markdown_lines == 0 then
            close_hover_win()
            return
        end

        close_hover_win()
        local _, win = vim.lsp.util.open_floating_preview(markdown_lines, "markdown", {
            relative = "mouse",
            border = "rounded",
            max_width = 84,
            max_height = 20,
            focusable = false,
            close_events = { "BufHidden", "InsertEnter", "CursorMoved", "WinScrolled" },
        })
        hover_win = win
    end)
end

-- 鼠标移动时防抖触发悬停
vim.keymap.set({ "n", "v" }, "<MouseMove>", function()
    if mouse_hover_enabled then
        hover_timer:stop()
        hover_timer:start(450, 0, vim.schedule_wrap(trigger_mouse_hover))
    end
    return "<MouseMove>"
end, { expr = true, silent = true, desc = "Debounced mouse hover info" })

local group = vim.api.nvim_create_augroup("CodeInteract", { clear = true })

vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave", "WinScrolled", "CmdlineEnter" }, {
    group = group,
    callback = function()
        hover_timer:stop()
        close_hover_win()
        last_hover_key = nil
    end,
})

-- 可选：光标停留自动触发 LSP Hover（默认关闭，<leader>th 切换）
vim.api.nvim_create_autocmd("CursorHold", {
    group = group,
    callback = function(ev)
        if not cursor_hover_enabled or has_floating_popup() then
            return
        end
        if vim.bo[ev.buf].buftype ~= "" then
            return
        end
        local clients = vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/hover" })
        if #clients > 0 then
            vim.lsp.buf.hover({
                border = "rounded",
                max_width = 88,
                max_height = 24,
                silent = true,
            })
        end
    end,
})

vim.keymap.set("n", "<leader>mh", function()
    mouse_hover_enabled = not mouse_hover_enabled
    if not mouse_hover_enabled then
        hover_timer:stop()
        close_hover_win()
    end
    vim.notify("Mouse hover: " .. (mouse_hover_enabled and "ON" or "OFF"), vim.log.levels.INFO)
end, { desc = "Toggle mouse hover info" })

vim.keymap.set("n", "<leader>th", function()
    cursor_hover_enabled = not cursor_hover_enabled
    vim.notify("Cursor auto-hover: " .. (cursor_hover_enabled and "ON" or "OFF"), vim.log.levels.INFO)
end, { desc = "Toggle cursor auto-hover" })

-- 轻量 Treesitter 作用域面包屑（WinBar，零插件）
local scope_node_types = {
    -- Rust
    function_item = true,
    impl_item = true,
    struct_item = true,
    enum_item = true,
    trait_item = true,
    mod_item = true,
    -- C / C++
    function_definition = true,
    class_specifier = true,
    struct_specifier = true,
    enum_specifier = true,
    namespace_definition = true,
    -- Lua / 通用
    function_declaration = true,
    method_definition = true,
    method_declaration = true,
    class_declaration = true,
    interface_declaration = true,
    module = true,
}

local function node_label(node, bufnr)
    local name_node = node:field("name")[1]
        or node:field("type")[1]
        or node:field("declarator")[1]
    if not name_node then
        return nil
    end

    local text = vim.treesitter.get_node_text(name_node, bufnr) or ""
    text = text:gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
    -- C++ declarator 只保留函数名及简短参数开头，避免整行过长
    if #text > 40 then
        text = text:sub(1, 37) .. "..."
    end
    if text == "" then
        return nil
    end

    if node:type() == "impl_item" then
        return "impl " .. text
    end
    return text
end

local function get_scope_nodes(bufnr)
    local ok_p, parser = pcall(vim.treesitter.get_parser, bufnr)
    if not ok_p or not parser then
        return {}
    end

    local ok, node = pcall(vim.treesitter.get_node, { bufnr = bufnr })
    if not ok or not node then
        pcall(parser.parse, parser)
        ok, node = pcall(vim.treesitter.get_node, { bufnr = bufnr })
        if not ok or not node then
            return {}
        end
    end

    local scopes = {}
    local cur = node
    while cur do
        if scope_node_types[cur:type()] then
            local label = node_label(cur, bufnr)
            if label then
                table.insert(scopes, 1, { node = cur, label = label })
            end
        end
        cur = cur:parent()
    end
    return scopes
end

local function update_winbar(bufnr)
    local winid = vim.api.nvim_get_current_win()
    if not vim.api.nvim_win_is_valid(winid)
        or vim.api.nvim_win_get_config(winid).relative ~= ""
        or vim.api.nvim_win_get_buf(winid) ~= bufnr
    then
        return
    end
    if vim.bo[bufnr].buftype ~= "" then
        vim.wo[winid].winbar = ""
        return
    end

    local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(bufnr))
    if ok and stats and stats.size > 300 * 1024 then
        vim.wo[winid].winbar = ""
        return
    end

    local scopes = get_scope_nodes(bufnr)
    if #scopes == 0 then
        vim.wo[winid].winbar = ""
        return
    end

    local parts = {}
    for _, s in ipairs(scopes) do
        -- 转义 statusline 中的 % 避免格式串报错
        local safe = s.label:gsub("%%", "%%%%")
        table.insert(parts, "%#WinBarScope#" .. safe .. "%*")
    end
    vim.wo[winid].winbar = " " .. table.concat(parts, "%#WinBarSep# › %*")
end

vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold", "CursorHoldI" }, {
    group = group,
    callback = function(ev)
        pcall(update_winbar, ev.buf)
    end,
})

-- <leader>sc: 浮窗预览当前嵌套代码块的定义头行（长函数内部很好用）
vim.keymap.set("n", "<leader>sc", function()
    local bufnr = vim.api.nvim_get_current_buf()
    local scopes = get_scope_nodes(bufnr)
    if #scopes == 0 then
        vim.notify("No enclosing code block found", vim.log.levels.INFO)
        return
    end

    local lines = {}
    local ft = vim.bo[bufnr].filetype
    for _, s in ipairs(scopes) do
        local start_row = s.node:start()
        local header = vim.api.nvim_buf_get_lines(bufnr, start_row, start_row + 1, false)[1] or s.label
        header = header:gsub("^%s+", "")
        table.insert(lines, string.format("%4d │ %s", start_row + 1, header))
    end

    local max_w = 0
    for _, l in ipairs(lines) do
        max_w = math.max(max_w, vim.fn.strdisplaywidth(l))
    end
    local width = math.min(math.max(max_w + 2, 24), 96)
    local height = math.min(#lines, 12)

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].modifiable = false
    if ft ~= "" then
        vim.bo[buf].filetype = ft
    end

    local win = vim.api.nvim_open_win(buf, false, {
        relative = "cursor",
        row = 1,
        col = 0,
        width = width,
        height = height,
        style = "minimal",
        border = "rounded",
        title = " Enclosing Scope ",
        title_pos = "center",
    })
    vim.wo[win].wrap = false

    vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave" }, {
        once = true,
        buffer = bufnr,
        callback = function()
            if vim.api.nvim_win_is_valid(win) then
                pcall(vim.api.nvim_win_close, win, true)
            end
        end,
    })
end, { desc = "Show enclosing code block headers" })

return M
