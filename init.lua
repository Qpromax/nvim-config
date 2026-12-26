vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- 基础选项
vim.opt.mouse = "a"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 8
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.updatetime = 250
vim.opt.winborder = "rounded"
vim.opt.undofile = false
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


-- 复制时短暂高亮
vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("HighlightOnYank", { clear = true }),
    callback = function()
        vim.hl.on_yank({ higroup = "YankHighlight", timeout = 180 })
    end,
})


-- 快捷键
vim.keymap.set("n", "<D-z>", "u")
vim.keymap.set("i", "<D-z>", "<Cmd>undo<CR>", { 
    desc = "Undo in insert mode" 
})
vim.keymap.set("n", "<D-s>", "<Cmd>write<CR>", {
    desc = "Save file",
})
vim.keymap.set("i", "<D-s>", "<Cmd>write<CR>", {
    desc = "Save file and stay in insert mode",
})
vim.keymap.set("v", "<D-c>", '"+y', {
    desc = "Copy to system clipboard",
})
vim.keymap.set("v", "<D-x>", '"+d', {
    desc = "Cut to system clipboard",
})
vim.keymap.set("v", "<BS>", "d", {
    desc = "Delete selection",
})
vim.keymap.set("i", "<D-a>", "<Esc>ggVG", { desc = "Select all" })
vim.keymap.set({ "n", "v" }, "<D-a>", "ggVG", { desc = "Select all" })
-- ========== 普通模式：Shift+方向键进入可视模式并选中 ==========
vim.keymap.set('n', '<S-Left>',  'v<Left>',  { noremap = true, silent = true })
vim.keymap.set('n', '<S-Right>', 'v<Right>', { noremap = true, silent = true })
vim.keymap.set('n', '<S-Up>',    'v<Up>',    { noremap = true, silent = true })
vim.keymap.set('n', '<S-Down>',  'v<Down>',  { noremap = true, silent = true })

-- ========== 插入模式：Shift+方向键退出插入并开始选中 ==========
vim.keymap.set('i', '<S-Left>',  '<Esc>v<Left>',  { noremap = true, silent = true })
vim.keymap.set('i', '<S-Right>', '<Esc>v<Right>', { noremap = true, silent = true })
vim.keymap.set('i', '<S-Up>',    '<Esc>v<Up>',    { noremap = true, silent = true })
vim.keymap.set('i', '<S-Down>',  '<Esc>v<Down>',  { noremap = true, silent = true })

-- ========== 可视模式：Shift+方向键继续扩展选区 ==========
vim.keymap.set('v', '<S-Left>',  '<Left>',  { noremap = true, silent = true })
vim.keymap.set('v', '<S-Right>', '<Right>', { noremap = true, silent = true })
vim.keymap.set('v', '<S-Up>',    '<Up>',    { noremap = true, silent = true })
vim.keymap.set('v', '<S-Down>',  '<Down>',  { noremap = true, silent = true })

-- ========== 可视模式：松开 Shift 的方向键 → 取消选区并移动 ==========
vim.keymap.set('v', '<Left>',  '<Esc><Left>',  { noremap = true, silent = true })
vim.keymap.set('v', '<Right>', '<Esc><Right>', { noremap = true, silent = true })
vim.keymap.set('v', '<Up>',    '<Esc><Up>',    { noremap = true, silent = true })
vim.keymap.set('v', '<Down>',  '<Esc><Down>',  { noremap = true, silent = true })


-- 插件管理
vim.pack.add({
    {
        src = "https://github.com/neovim/nvim-lspconfig",
    },
    {
        src = "https://github.com/Saghen/blink.cmp",
    },
    {
        src = "https://github.com/nvim-treesitter/nvim-treesitter",
    },
    {
        src = "https://github.com/mason-org/mason.nvim",
    },
    {
        src = "https://github.com/nvim-lua/plenary.nvim",
        src = "https://github.com/lewis6991/gitsigns.nvim",
    },
})


-- LSP 与交互增强
require("lsp")
require("highlights")
require("interact")
require("mason").setup()

-- Tree-sitter
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
    callback = function(ev)
        local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(ev.buf))
        if ok and stats and stats.size > 300 * 1024 then
            return
        end
        pcall(vim.treesitter.start, ev.buf)
    end,
})

-- git 追踪
require('gitsigns').setup {
  signs = {
    add          = { text = '+' },
    change       = { text = '┃' },
    delete       = { text = '_' },
    topdelete    = { text = '‾' },
    changedelete = { text = '┃' },
    untracked    = { text = '┆' },
  },
  signcolumn = true,

  -- 显式关闭所有高性能不需要的模块
  signs_staged_enable = false,
  numhl = false,
  linehl = false,
  word_diff = false,
  current_line_blame = false,

  -- 性能相关选项
  update_debounce = 100,
  max_file_length = 40000,
  diff_opts = {
    algorithm = 'histogram',
    internal = true,
  },
}

-- 自动补全
require("blink.cmp").setup({
    keymap = {
        -- super-tab：<Tab> 接受当前选中补全 / 跳转 snippet；保留 <CR> 换行防误触
        -- 已自带 <C-n>/<C-p>/↑↓ 切换、<C-b>/<C-f> 滚动文档、<C-k> 签名帮助、<C-e> 取消、<C-space> 显示/文档
        preset = "super-tab",
    },

    completion = {
        -- 默认预选首项但不提前改写文本，配合 <Tab> 一键确认；<C-n>/<C-p>/方向键切换
        list = {
            selection = {
                preselect = true,
                auto_insert = false,
            },
        },
        -- 接受函数/方法补全时自动补全括号
        accept = {
            auto_brackets = {
                enabled = true,
            },
        },
        -- 行内幽灵预览，直观显示按 <Tab> 会补全的内容
        ghost_text = {
            enabled = true,
        },
        menu = {
            border = "rounded",
            draw = {
                treesitter = { "lsp" },
                columns = {
                    { "kind_icon" },
                    { "label", "label_description", gap = 1 },
                    { "source_name" },
                },
                components = {
                    source_name = {
                        text = function(ctx)
                            return "[" .. ctx.source_name .. "]"
                        end,
                        highlight = "BlinkCmpSource",
                    },
                },
            },
        },
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 200,
            window = {
                border = "rounded",
            },
        },
    },

    -- 输入函数参数时自动显示签名提示（保持紧凑，不重复铺开大段文档）
    signature = {
        enabled = true,
        window = {
            border = "rounded",
            show_documentation = false,
        },
    },

    -- 命令行补全：仅在 : 命令模式自动弹出菜单，不预选避免回车误替换命令
    cmdline = {
        enabled = true,
        keymap = {
            preset = "cmdline",
        },
        completion = {
            list = {
                selection = {
                    preselect = false,
                    auto_insert = true,
                },
            },
            menu = {
                auto_show = function()
                    return vim.fn.getcmdtype() == ":"
                end,
            },
        },
    },

    sources = {
        default = { "lsp", "path", "snippets", "buffer" },
    },

    fuzzy = {
        implementation = "prefer_rust",
    },
})


