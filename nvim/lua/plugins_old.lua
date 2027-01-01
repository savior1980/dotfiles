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

	-- Setup lazy.nvim
	require("lazy").setup({
		spec = {
			-- add your plugins here
			"folke/neodev.nvim",
			"folke/which-key.nvim",
			{ "folke/neoconf.nvim", cmd = "Neoconf" },
			"nvim-lualine/lualine.nvim",
			"kyazdani42/nvim-web-devicons",
			"akinsho/bufferline.nvim",
			"ryanoasis/vim-devicons",
			"shaunsingh/nord.nvim",
			"maksimr/vim-jsbeautify",
			--"ghifarit53/tokyonight-vim",
			"folke/tokyonight.nvim",
			{ "rose-pine/neovim", name = "rose-pine" },
			"EdenEast/nightfox.nvim",
			"marko-cerovac/material.nvim",
			"sbdchd/neoformat",
			{ "prettier/vim-prettier", cmd = "Yarn install" },
			"stevearc/dressing.nvim",
			"kyazdani42/nvim-tree.lua", -- Nerdtree replacement
			"sheerun/vim-polyglot",
			--"chrisbra/Colorizer",
			"vim-scripts/loremipsum", --  "SirVer/ultisnips",
			"honza/vim-snippets",
			"dkarter/bullets.vim",
			"karb94/neoscroll.nvim",
			"nvim-lua/plenary.nvim",
			"nvim-telescope/telescope.nvim",
			"lukas-reineke/indent-blankline.nvim",
			-- { "nvim-treesitter/nvim-treesitter", lazy= false, build = ':TSUpdate', cmd = "TSUpdate" },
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
      "c", "lua", "vim", "vimdoc", "query",
      "elixir", "heex", "javascript", "html",
      "python", "yaml", "xml", "ruby",
      "markdown", "markdown_inline",
      "cmake", "typescript", "jinja", "jinja_inline",
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup(
        "UserTreesitter", { clear = true }
      ),
      callback = function(ev)
        local lang = vim.treesitter.language.get_lang(
          vim.bo[ev.buf].filetype
        )

        if lang and vim.treesitter.language.add(lang) then
          vim.treesitter.start(ev.buf, lang)
          if vim.treesitter.query.get(lang, "indents") then
            vim.bo[ev.buf].indentexpr =
              "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      end,
    })
  end,
},

            { "HiPhish/rainbow-delimiters.nvim" },

			{ "echasnovski/mini.indentscope", version = "*" },
			{ "godlygeek/tabular", ft = "markdown" },
			{ "plasticboy/vim-markdown", ft = "markdown" },
			{
				"OXY2DEV/markview.nvim",
				lazy = false, -- Recommended
				ft = "markdown", -- If you decide to lazy-load anyway

				dependencies = {
					"nvim-treesitter/nvim-treesitter",
					"nvim-tree/nvim-web-devicons",
				},
			},
			"ggandor/lightspeed.nvim",
			"ethanholz/nvim-lastplace",
			"windwp/nvim-ts-autotag", -- From Vim
			"hashrocket/vim-macdown",
			"junegunn/vim-peekaboo",
			"SidOfc/mkdx",
			"norcalli/nvim-colorizer.lua",
			"tpope/vim-unimpaired",
			{
				"folke/trouble.nvim",
				requires = "kyazdani42/nvim-web-devicons",
				config = function()
					require("trouble").setup({
						{
							position = "bottom", -- position of the list can be: bottom, top, left, right
							height = 10, -- height of the trouble list when position is top or bottom
							width = 50, -- width of the list when position is left or right
							icons = true, -- use devicons for filenames
							mode = "workspace_diagnostics", -- "workspace_diagnostics", "document_diagnostics", "quickfix", "lsp_references", "loclist"
							fold_open = "", -- icon used for open folds
							fold_closed = "", -- icon used for closed folds
							group = true, -- group results by file
							padding = true, -- add an extra new line on top of the list
							action_keys = { -- key mappings for actions in the trouble list
								-- map to {} to remove a mapping, for example:
								-- close = {},
								close = "q", -- close the list
								cancel = "<esc>", -- cancel the preview and get back to your last window / buffer / cursor
								refresh = "r", -- manually refresh
								jump = { "<cr>", "<tab>" }, -- jump to the diagnostic or open / close folds
								open_split = { "<c-x>" }, -- open buffer in new split
								open_vsplit = { "<c-v>" }, -- open buffer in new vsplit
								open_tab = { "<c-t>" }, -- open buffer in new tab
								jump_close = { "o" }, -- jump to the diagnostic and close the list
								toggle_mode = "m", -- toggle between "workspace" and "document" diagnostics mode
								toggle_preview = "P", -- toggle auto_preview
								hover = "K", -- opens a small popup with the full multiline message
								preview = "p", -- preview the diagnostic location
								close_folds = { "zM", "zm" }, -- close all folds
								open_folds = { "zR", "zr" }, -- open all folds
								toggle_fold = { "zA", "za" }, -- toggle fold of current file
								previous = "k", -- preview item
								next = "j", -- next item
							},
							indent_lines = true, -- add an indent guide below the fold icons
							auto_open = false, -- automatically open the list when you have diagnostics
							auto_close = false, -- automatically close the list when you have no diagnostics
							auto_preview = true, -- automatically preview the location of the diagnostic. <esc> to close preview and go back to last window
							auto_fold = false, -- automatically fold a file trouble list at creation
							auto_jump = { "lsp_definitions" }, -- for the given modes, automatically jump if there is only a single result
							signs = {
								-- icons / text used for a diagnostic
								error = "",
								warning = "",
								hint = "",
								information = "",
								other = "﫠",
							},
							use_diagnostic_signs = false, -- enabling this will use the signs defined in your lsp client
						},
					})
				end,
			},
			{
				"folke/snacks.nvim",
				priority = 1000,
				lazy = false,
				--@type snacks.Config
				opts = {
					-- your configuration comes here
					-- or leave it empty to use the default settings
					-- refer to the configuration section below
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
			{
				"hrsh7th/nvim-cmp",
				event = "InsertEnter",
				dependencies = {
					"hrsh7th/cmp-buffer", -- source for text in buffer
					"hrsh7th/cmp-path", -- source for file system paths
					{
						"L3MON4D3/LuaSnip",
						-- follow latest release.
						version = "v2.*", -- Replace <CurrentMajor> by the latest released major (first number of latest release)
						-- install jsregexp (optional!).
						build = "make install_jsregexp",
					},
					"saadparwaiz1/cmp_luasnip", -- for autocompletion
					"rafamadriz/friendly-snippets", -- useful snippets
					"onsails/lspkind.nvim", -- vs-code like pictograms
				},
				config = function()
					local cmp = require("cmp")

					local luasnip = require("luasnip")

					local lspkind = require("lspkind")

					-- loads vscode style snippets from installed plugins (e.g. friendly-snippets)
					require("luasnip.loaders.from_vscode").lazy_load()

					cmp.setup({
						completion = {
							completeopt = "menu,menuone,preview,noselect",
						},
						snippet = { -- configure how nvim-cmp interacts with snippet engine
							expand = function(args)
								luasnip.lsp_expand(args.body)
							end,
						},
						mapping = cmp.mapping.preset.insert({
							["<C-k>"] = cmp.mapping.select_prev_item(), -- previous suggestion
							["<C-j>"] = cmp.mapping.select_next_item(), -- next suggestion
							["<C-b>"] = cmp.mapping.scroll_docs(-4),
							["<C-f>"] = cmp.mapping.scroll_docs(4),
							["<C-Space>"] = cmp.mapping.complete(), -- show completion suggestions
							["<C-e>"] = cmp.mapping.abort(), -- close completion window
							["<CR>"] = cmp.mapping.confirm({ select = false }),
						}),
						-- sources for autocompletion
						sources = cmp.config.sources({
							{ name = "luasnip" }, -- snippets
							{ name = "buffer" }, -- text within current buffer
							{ name = "path" }, -- file system paths
						}),

						-- configure lspkind for vs-code like pictograms in completion menu
						formatting = {
							format = lspkind.cmp_format({
								maxwidth = 50,
								ellipsis_char = "…",
							}),
						},
					})
				end,
			},

			-- formatting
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
						format_on_save = {
							lsp_fallback = true,
							async = false,
							timeout_ms = 1000,
						},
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
			{
				"kylechui/nvim-surround",
				config = function()
					require("nvim-surround").setup({
						-- Configuration here, or leave empty to use defaults
					})
				end,
			}, -- NerdCommenter replacement
			{
				"numToStr/Comment.nvim",
				event = { "BufReadPre", "BufNewFile" },
				dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
				config = function()
					-- import comment plugin safely
					local comment = require("Comment")

					local ts_context_commentstring = require("ts_context_commentstring.integrations.comment_nvim")

					-- enable comment
					comment.setup({
						-- for commenting tsx, jsx, svelte, html files
						pre_hook = ts_context_commentstring.create_pre_hook(),
					})
				end,
			},
			{
				"windwp/nvim-autopairs",
				config = function()
					require("nvim-autopairs").setup({})
				end,
			},
            {
  "kkrampis/codex.nvim",
  lazy = false,
  cmd = { "Codex", "CodexToggle" }, -- Optional: Load only on command execution
  keys = {
    {
      "<leder>b", -- Change this to your preferred keybinding
      function() require("codex").toggle() end,
      desc = "Toggle Codex popup or side-panel",
      mode = { "n", "t" }
    },
  },
  opts = {
    keymaps     = {
      toggle = "<leader>b", -- Keybind to toggle Codex window (Disabled by default, watch out for conflicts),
      quit = "<C-q>", -- Keybind to close the Codex window (default: Ctrl + q)
    },         -- Disable internal default keymap (<leader>cc -> :CodexToggle),
    border      = "rounded",  -- Options: 'single', 'double', or 'rounded'
    width       = 0.8,        -- Width of the floating window (0.0 to 1.0)
    height      = 0.8,        -- Height of the floating window (0.0 to 1.0)
    model       = nil,        -- Optional: pass a string to use a specific model (e.g., 'o3-mini')
    autoinstall = true,       -- Automatically install the Codex CLI if not found
    panel       = false,      -- Open Codex in a side-panel (vertical split) instead of floating window
    use_buffer  = false,      -- Capture Codex stdout into a normal buffer instead of a terminal buffer
  },
},
            {
  "zbirenbaum/copilot.lua",
  cmd = "Copilot",
  build = ":Copilot auth",
  event = "BufReadPost",
  requires = {"copilotlsp-nvim/copilot-lsp", },
  opts = {
    suggestion = {
      enabled = not vim.g.ai_cmp,
      auto_trigger = true,
      hide_during_completion = vim.g.ai_cmp,
      keymap = {
        accept = "<Tab>", -- handled by nvim-cmp / blink.cmp                   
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
  "weavon/weavon",
  config = function(plugin)
    vim.opt.rtp:append(plugin.dir .. "/plugins/weavon.nvim")
    require("weavon").setup({})
  end,
},
--             {
--   "neovim/nvim-lspconfig",
--   opts = {
--     servers = {
--       -- copilot.lua only works with its own copilot lsp server
--       copilot = { enabled = false },
--     },
--   },
-- },
{
    "CopilotC-Nvim/CopilotChat.nvim",
    dependencies = {
      { "nvim-lua/plenary.nvim", branch = "master" },
    },
    build = "make tiktoken",
    opts = {
      -- See Configuration section for options
         {
  model = 'gpt-4.1',           -- AI model to use
  temperature = 0.1,           -- Lower = focused, higher = creative
  window = {
    layout = 'vertical',       -- 'vertical', 'horizontal', 'float'
    width = 0.5,              -- 50% of screen width
  },
  auto_insert_mode = true,     -- Enter insert mode when opening
}
    },
  },

			{
				"epwalsh/obsidian.nvim",
				version = "*", -- recommended, use latest release instead of latest commit
				lazy = true,
				ft = "markdown",
				-- Replace the above line with this if you only want to load obsidian.nvim for markdown files in your vault:
				-- event = {
				--   -- If you want to use the home shortcut '~' here you need to call 'vim.fn.expand'.
				--   -- E.g. "BufReadPre " .. vim.fn.expand "~" .. "/my-vault/*.md"
				--   -- refer to `:h file-pattern` for more examples
				--   "BufReadPre path/to/my-vault/*.md",
				--   "BufNewFile path/to/my-vault/*.md",
				-- },
				dependencies = {
					-- Required.
					"nvim-lua/plenary.nvim",

					-- see below for full list of optional dependencies 👇
				},
				opts = {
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

					-- see below for full list of options 👇
				},
			},
			{
				"saghen/blink.nvim",
				build = "cargo build --release", -- for delimiters
				keys = {
					-- chartoggle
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

					-- tree
					{ "<C-e>", "<cmd>BlinkTree reveal<cr>", desc = "Reveal current file in tree" },
					{ "<leader>E", "<cmd>BlinkTree toggle<cr>", desc = "Reveal current file in tree" },
					{ "<leader>e", "<cmd>BlinkTree toggle-focus<cr>", desc = "Toggle file tree focus" },
				},
				-- all modules handle lazy loading internally
				lazy = false,
				opts = {
					chartoggle = { enabled = true },
					tree = { enabled = true },
				},
			},
		},
	})

	require("nvim-tree").setup({
		disable_netrw = false,
		hijack_netrw = true,
		-- open_on_setup = false,
		-- ignore_ft_on_setup = {},
		auto_reload_on_write = true,
		open_on_tab = false,
		hijack_cursor = false,
		update_cwd = false,
		hijack_unnamed_buffer_when_opening = false,
		hijack_directories = { enable = true, auto_open = true },
		diagnostics = {
			enable = false,
			icons = { hint = "", info = "", warning = "", error = "" },
		},
		update_focused_file = {
			enable = false,
			update_cwd = false,
			ignore_list = {},
		},
		system_open = { cmd = nil, args = {} },
		filters = { dotfiles = false, custom = {} },
		git = { enable = true, ignore = true, timeout = 500 },
		view = {
			width = 30,
			-- height = 30,
			-- hide_root_folder = false,
			side = "left",
			preserve_window_proportions = false,
			-- mappings = {custom_only = false, list = {}},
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
			-- theme = theme,
			component_separators = "",
			section_separators = { left = "", right = "" },
			-- section_separators = {left = '', right = ''}
		},
        opts = function(_, opts)
  table.insert(
    opts.sections.lualine_x,
    2,
    LazyVim.lualine.status(LazyVim.config.icons.kinds.Copilot, function()
      local clients = package.loaded["copilot"] and vim.lsp.get_clients({ name = "copilot", bufnr = 0 }) or {}
      if #clients > 0 then
        local status = require("copilot.status").data.status
        return (status == "InProgress" and "pending") or (status == "Warning" and "error") or "ok"
      end
    end)
  )
end
	})

    require('codex').status()

	require("bufferline").setup({
		options = {
			-- indicator = {
			-- 	icon = "|", -- this should be omitted if indicator style is not 'icon'
			-- 	style = "icon",
			-- },
			buffer_close_icon = "", -- '',
			modified_icon = "●",
			close_icon = "",
			left_trunc_marker = "",
			right_trunc_marker = "",
			separator_style = "slant",
			themable = true,
			transparent_background = true,
		},
	})
	-- necessary to change the background color to match the icon background in bufferline
	require("tokyonight").setup({
		on_highlights = function(hl, c)
			hl.Normal = { bg = "#14161B" }
			hl.BufferlineFileIcon = {
				bg = c.bg_dark,
			}
		end,
	})

	-- neoscroll
	require("neoscroll").setup()

	-- identlines
	require("ibl").setup() -- {space_char_blankline = " "}
	require("mini.indentscope").setup()

	-- lastplace
	require("nvim-lastplace").setup({
		lastplace_ignore_buftype = { "quickfix", "nofile", "help" },
		lastplace_ignore_filetype = {
			"gitcommit",
			"gitrebase",
			"svn",
			"hgcommit",
		},
		lastplace_open_folds = true,
	})

	require("lightspeed").setup({
		ignore_case = false,
		exit_after_idle_msecs = { unlabeled = nil, labeled = nil },
		--- s/x ---
		jump_to_unique_chars = { safety_timeout = 400 },
		match_only_the_start_of_same_char_seqs = true,
		force_beacons_into_match_width = false,
		-- Display characters in a custom way in the highlighted matches.
		substitute_chars = { ["\r"] = "¬" },
		-- These keys are captured directly by the plugin at runtime.
		special_keys = {
			next_match_group = "<space>",
			prev_match_group = "<tab>",
		},
		--- f/t ---
		limit_ft_matches = 4,
		repeat_ft_with_target_char = false,
	})

	require("nightfox").setup({
		options = {
			-- Compiled file's destination location
			compile_path = vim.fn.stdpath("cache") .. "/nightfox",
			compile_file_suffix = "_compiled", -- Compiled file suffix
			transparent = false, -- Disable setting background
			terminal_colors = true, -- Set terminal colors (vim.g.terminal_color_*) used in `:terminal`
			dim_inactive = false, -- Non focused panes set to alternative background
			module_default = true, -- Default enable value for modules
			colorblind = {
				enable = false, -- Enable colorblind support
				simulate_only = false, -- Only show simulated colorblind colors and not diff shifted
				severity = {
					protan = 0, -- Severity [0,1] for protan (red)
					deutan = 0, -- Severity [0,1] for deutan (green)
					tritan = 0, -- Severity [0,1] for tritan (blue)
				},
			},
			styles = { -- Style to be applied to different syntax groups
				comments = "NONE", -- Value is any valid attr-list value `:help attr-list`
				conditionals = "NONE",
				constants = "NONE",
				functions = "NONE",
				keywords = "NONE",
				numbers = "NONE",
				operators = "NONE",
				strings = "NONE",
				types = "NONE",
				variables = "NONE",
			},
			inverse = { -- Inverse highlight for different types
				match_paren = false,
				visual = false,
				search = false,
			},
			modules = { -- List of various plugins and additional options
				-- ...
			},
		},
		palettes = {},
		specs = {},
		groups = {},
	})

	require("colorizer").setup()

	-- end requires
end

return M
