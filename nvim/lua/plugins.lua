
local M = {}

function M.setup()
    -- Bootstrap lazy.nvim
    local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
    if not (vim.uv or vim.loop).fs_stat(lazypath) then
        local lazyrepo = "https://github.com/folke/lazy.nvim.git"
        local out = vim.fn.system({
            "git",
            "clone",
            "--filter=blob:none",
            "--branch=stable",
            lazyrepo,
            lazypath,
        })
        if vim.v.shell_error ~= 0 then
            vim.api.nvim_echo({
                { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
                { out, "WarningMsg" },
                { "\nPress any key to exit..." },
            }, true, {})
            vim.fn.getchar()
            os.exit(1)
        end
    end
    vim.opt.rtp:prepend(lazypath)

    vim.opt.termguicolors = true

    require("lazy").setup({
        spec = {
            -- Dev / UI
            { "folke/lazydev.nvim", ft = "lua", opts = {} },
            "folke/which-key.nvim",
            "nvim-lualine/lualine.nvim",
            "nvim-tree/nvim-web-devicons",
            "akinsho/bufferline.nvim",
            "nvim-tree/nvim-tree.lua",
            { "HiPhish/rainbow-delimiters.nvim" },
            "catgoose/nvim-colorizer.lua",

            -- Colorschemes
            "folke/tokyonight.nvim",
            "EdenEast/nightfox.nvim",

            -- Navigation
            {
                "nvim-telescope/telescope.nvim",
                dependencies = { "nvim-lua/plenary.nvim" },
            },
            "junegunn/vim-peekaboo",
            "tpope/vim-unimpaired",

            -- Treesitter
            {
                "nvim-treesitter/nvim-treesitter",
                branch = "main",
                lazy = false,
                build = ":TSUpdate",
                config = function()
                    vim.filetype.add({
                        extension = { njk = "html" },
                    })

                    require("nvim-treesitter").install({
                        "elixir", "heex", "javascript", "html",
                        "python", "yaml", "xml", "ruby",
                        "cmake", "typescript", "jinja", "jinja_inline",
                    })

                    vim.api.nvim_create_autocmd("FileType", {
                        group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
                        callback = function(ev)
                            local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
                            if lang and vim.treesitter.language.add(lang) then
                                if pcall(vim.treesitter.start, ev.buf, lang) then
                                    if vim.treesitter.query.get(lang, "indents") then
                                        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                                    end
                                end
                            end
                        end,
                    })
                end,
            },
            { "windwp/nvim-ts-autotag", opts = {} },

            -- Markdown / notes
            "dkarter/bullets.vim",
            {
                "OXY2DEV/markview.nvim",
                lazy = false,
                dependencies = {
                    "nvim-treesitter/nvim-treesitter",
                    "nvim-tree/nvim-web-devicons",
                },
            },
            {
                "obsidian-nvim/obsidian.nvim",
                version = "*",
                lazy = true,
                ft = "markdown",
                dependencies = { "nvim-lua/plenary.nvim" },
                opts = {
                    legacy_commands = false,
                    workspaces = {
                        {
                            name = "volotea",
                            path = "~/Library/Mobile Documents/iCloud~md~obsidian/Documents/volotea/",
                        },
                        {
                            name = "personal",
                            path = "~/Library/Mobile Documents/iCloud~md~obsidian/Documents/personal/",
                        },
                    },
                },
            },

            -- Diagnostics
            {
                "folke/trouble.nvim",
                cmd = "Trouble",
                dependencies = { "nvim-tree/nvim-web-devicons" },
                opts = {},
            },

            -- Snacks (input, notifier, indent, scroll, etc.)
            {
                "folke/snacks.nvim",
                priority = 1000,
                lazy = false,
                opts = {
                    bigfile = { enabled = true },
                    dashboard = { enabled = true },
                    indent = { enabled = true },
                    input = { enabled = true },
                    notifier = { enabled = true },
                    quickfile = { enabled = true },
                    scroll = { enabled = true },
                    statuscolumn = { enabled = true },
                    words = { enabled = true },
                },
            },

            -- Completion
            {
                "hrsh7th/nvim-cmp",
                event = "InsertEnter",
                dependencies = {
                    "hrsh7th/cmp-buffer",
                    "hrsh7th/cmp-path",
                    {
                        "L3MON4D3/LuaSnip",
                        version = "v2.*",
                        build = "make install_jsregexp",
                    },
                    "saadparwaiz1/cmp_luasnip",
                    "rafamadriz/friendly-snippets",
                    "onsails/lspkind.nvim",
                },
                config = function()
                    local cmp = require("cmp")
                    local luasnip = require("luasnip")
                    local lspkind = require("lspkind")

                    require("luasnip.loaders.from_vscode").lazy_load()

                    cmp.setup({
                        completion = {
                            completeopt = "menu,menuone,preview,noselect",
                        },
                        snippet = {
                            expand = function(args)
                                luasnip.lsp_expand(args.body)
                            end,
                        },
                        mapping = cmp.mapping.preset.insert({
                            ["<C-k>"] = cmp.mapping.select_prev_item(),
                            ["<C-j>"] = cmp.mapping.select_next_item(),
                            ["<C-b>"] = cmp.mapping.scroll_docs(-4),
                            ["<C-f>"] = cmp.mapping.scroll_docs(4),
                            ["<C-Space>"] = cmp.mapping.complete(),
                            ["<C-e>"] = cmp.mapping.abort(),
                            ["<CR>"] = cmp.mapping.confirm({ select = false }),
                        }),
                        sources = cmp.config.sources({
                            { name = "luasnip" },
                            { name = "buffer" },
                            { name = "path" },
                        }),
                        formatting = {
                            format = lspkind.cmp_format({
                                maxwidth = 50,
                                ellipsis_char = "…",
                            }),
                        },
                    })
                end,
            },

            -- Formatting
            {
                "stevearc/conform.nvim",
                event = { "BufReadPre", "BufNewFile" },
                config = function()
                    local conform = require("conform")

                    conform.setup({
                        formatters_by_ft = {
                            javascript = { "prettier" },
                            typescript = { "prettier" },
                            javascriptreact = { "prettier" },
                            typescriptreact = { "prettier" },
                            svelte = { "prettier" },
                            css = { "prettier" },
                            html = { "prettier" },
                            json = { "prettier" },
                            yaml = { "prettier" },
                            markdown = { "prettier" },
                            graphql = { "prettier" },
                            liquid = { "prettier" },
                            lua = { "stylua" },
                            python = { "isort", "black" },
                        },
                        --format_on_save = {
                        --   lsp_fallback = true,
                        --    async = false,
                        --    timeout_ms = 1000,
                        --},
                    })

                    vim.keymap.set({ "n", "v" }, "<leader>mp", function()
                        conform.format({
                            lsp_fallback = true,
                            async = false,
                            timeout_ms = 1000,
                        })
                    end, { desc = "Format file or range (in visual mode)" })
                end,
            },

            -- Editing
            { "kylechui/nvim-surround", event = "VeryLazy", opts = {} },
            { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },

            -- AI
            {
                "kkrampis/codex.nvim",
                cmd = { "Codex", "CodexToggle" },
                keys = {
                    {
                        "<leader>b",
                        function()
                            require("codex").toggle()
                        end,
                        desc = "Toggle Codex popup or side-panel",
                        mode = { "n", "t" },
                    },
                },
                opts = {
                    keymaps = {
                        quit = "<C-q>",
                    },
                    border = "rounded",
                    width = 0.8,
                    height = 0.8,
                    model = nil,
                    autoinstall = true,
                    panel = false,
                    use_buffer = false,
                },
            },
            {
                "zbirenbaum/copilot.lua",
                cmd = "Copilot",
                event = "BufReadPost",
                opts = {
                    suggestion = {
                        enabled = true,
                        auto_trigger = true,
                        keymap = {
                            accept = "<Tab>",
                            next = "<M-]>",
                            prev = "<M-[>",
                        },
                    },
                    panel = { enabled = false },
                    filetypes = {
                        markdown = true,
                        help = true,
                    },
                },
            },
            {
                "CopilotC-Nvim/CopilotChat.nvim",
                cmd = { "CopilotChat", "CopilotChatToggle", "CopilotChatOpen" },
                dependencies = {
                    { "nvim-lua/plenary.nvim", branch = "master" },
                },
                build = "make tiktoken",
                opts = {
                    model = "gpt-4.1",
                    temperature = 0.1,
                    window = {
                        layout = "vertical",
                        width = 0.5,
                    },
                    auto_insert_mode = true,
                },
            },
            {
                "weavon/weavon",
                config = function(plugin)
                    vim.opt.rtp:append(plugin.dir .. "/plugins/weavon.nvim")
                    require("weavon").setup({})
                end,
            },

            -- blink.nvim: only chartoggle (no rust build needed)
            {
                "saghen/blink.nvim",
                lazy = false,
                keys = {
                    {
                        "<C-;>",
                        function()
                            require("blink.chartoggle").toggle_char_eol(";")
                        end,
                        mode = { "n", "v" },
                        desc = "Toggle ; at eol",
                    },
                    {
                        ",",
                        function()
                            require("blink.chartoggle").toggle_char_eol(",")
                        end,
                        mode = { "n", "v" },
                        desc = "Toggle , at eol",
                    },
                },
                opts = {
                    chartoggle = { enabled = true },
                    tree = { enabled = false },
                },
            },
        },
    })

    require("nvim-tree").setup({
        disable_netrw = false,
        hijack_netrw = true,
        auto_reload_on_write = true,
        open_on_tab = false,
        hijack_cursor = false,
        update_cwd = false,
        hijack_unnamed_buffer_when_opening = false,
        hijack_directories = { enable = true, auto_open = true },
        diagnostics = {
            enable = false,
            icons = { hint = "", info = "", warning = "", error = "" },
        },
        update_focused_file = {
            enable = false,
            update_cwd = false,
            ignore_list = {},
        },
        --system_open = { cmd = nil, args = {} },
        filters = { dotfiles = false, custom = {} },
        git = { enable = true, ignore = true, timeout = 500 },
        view = {
            width = 30,
            side = "left",
            preserve_window_proportions = false,
            number = false,
            relativenumber = false,
            signcolumn = "yes",
        },
        trash = { cmd = "trash", require_confirm = true },
        actions = {
            change_dir = { enable = true, global = false },
            open_file = {
                quit_on_open = false,
                window_picker = {
                    enable = true,
                    chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890",
                    exclude = { filetype = { "notify", "packer", "qf" } },
                },
            },
        },
    })

    require("lualine").setup({
        options = {
            component_separators = "",
            section_separators = { left = '', right = '' },
            --section_separators = { left = '', right = '' },
        },
    })

    require("bufferline").setup({
        options = {
            buffer_close_icon = "x",
            modified_icon = "●",
            close_icon = "x",
            left_trunc_marker = "",
            right_trunc_marker = "",
            separator_style = "slant",
            themable = true,
            transparent_background = true,
        },
    })

    -- match icon background in bufferline
    require("tokyonight").setup({
        on_highlights = function(hl, c)
            hl.Normal = { bg = "#14161B" }
            hl.BufferlineFileIcon = { bg = c.bg_dark }
        end,
    })

    require("nightfox").setup()
    require("colorizer").setup()

    -- Restore last cursor position
    vim.api.nvim_create_autocmd("BufReadPost", {
        callback = function(ev)
            local ft = vim.bo[ev.buf].filetype
            if vim.bo[ev.buf].buftype ~= "" or vim.tbl_contains({ "gitcommit", "gitrebase", "svn", "hgcommit" }, ft) then
                return
            end
            local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
            if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
                pcall(vim.api.nvim_win_set_cursor, 0, mark)
                vim.cmd("normal! zv")
            end
        end,
    })
end

return M
