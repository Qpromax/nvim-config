vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- 基础选项
vim.opt.mouse = "a"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.scrolloff = 5
vim.opt.sidescrolloff = 8
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.updatetime = 250
vim.opt.winborder = "rounded"
vim.opt.swapfile = true
vim.opt.mousemoveevent = true
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.fillchars = { eob = " ", fold = " ", diff = "╱" }

-- 语法高亮代码折叠（默认全部展开，foldtext="" 保留 Treesitter 色彩）
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldtext = ""

-- 透明背景与配色方案已统一移至 lua/highlights.lua（支持主题切换后自动保留）

-- 复制时短暂高亮
vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("HighlightOnYank", { clear = true }),
    callback = function()
        vim.hl.on_yank({ higroup = "YankHighlight", timeout = 180 })
    end,
})

-- 快捷键
vim.keymap.set("n", "<D-z>", "u")
vim.keymap.set("i", "<D-z>", "<Esc>ui")
vim.keymap.set("n", "<D-s>", "<Cmd>write<CR>", {
    desc = "Save file",
})
vim.keymap.set("i", "<D-s>", "<Esc><Cmd>write<CR>a", {
    desc = "Save file and stay in insert mode",
})
vim.keymap.set("x", "<D-c>", '"+y', {
    desc = "Copy to system clipboard",
})
vim.keymap.set("x", "<D-x>", '"+d', {
    desc = "Cut to system clipboard",
})
vim.keymap.set({"n", "v", "i"}, "<D-a>", "<Esc>ggVG", {
    desc = "Select all" 
})
vim.keymap.set("x", "<BS>", "d", {
    desc = "Delete selection",
})

-- 插件管理
vim.pack.add({
    {
        src = "https://github.com/neovim/nvim-lspconfig",
        version = "master",
    },
    {
        src = "https://github.com/Saghen/blink.cmp",
        version = "main",
    },
    {
        src = "https://github.com/nvim-treesitter/nvim-treesitter",
        version = "main",
    },
    {
        src = "https://github.com/mason-org/mason.nvim",
        version = "main",
    },
})

-- LSP 与交互增强
require("lsp")
require("highlights")
require("interact")
require("mason").setup()

-- Tree-sitter
vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
        local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(ev.buf))
        if ok and stats and stats.size > 300 * 1024 then
            return
        end
        pcall(vim.treesitter.start, ev.buf)
    end,
})
-- 自动补全
require("blink.cmp").setup({
    keymap = {
        preset = "default",
    },

    completion = {
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 300,
        },
    },

    sources = {
        default = { "lsp", "path", "snippets", "buffer" },
    },

    fuzzy = {
        implementation = "prefer_rust",
    },
})


