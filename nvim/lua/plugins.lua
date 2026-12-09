-- C:\Users\{users}\AppData\Local\nvim\lua\plugins.lua

return {
	-- Gruvbox Material
	{
		"sainnhe/gruvbox-material",
		lazy = false,
		priority = 1000,
		config = function()
			vim.g.gruvbox_material_background = "hard"
			vim.cmd([[colorscheme gruvbox-material]])
		end,
	},

	-- LSP マネージャー & 自動インストーラー
	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = {
			"williamboman/mason.nvim",
			{
				"WhoIsSethDaniel/mason-tool-installer.nvim",
				opts = { ui = { border = "rounded" } },
			},
		},
		config = function()
			require("mason").setup()

			-- LSPやフォーマッタの自動導入設定
			require("mason-tool-installer").setup({
				ensure_installed = {
					-- LSP
					"lua_ls",
					"marksman",
					"bashls",
					"ts_ls",
					-- フォーマッタ
					"stylua",
					"prettier",
				},
			})

			require("mason-lspconfig").setup({
				ensure_installed = { "lua_ls", "marksman", "bashls", "ts_ls" },
			})

			vim.lsp.config("lua_ls", {
				cmd = { "lua-language-server" },
				root_markers = { ".git", ".luarc.json" },
				filetypes = { "lua" },
			})

			vim.lsp.config("marksman", {
				cmd = { "marksman", "server" },
				root_markers = { ".git", ".marksman.toml" },
				filetypes = { "markdown" },
			})

			vim.lsp.config("bashls", {
				cmd = { "bash-language-server", "start" },
				filetypes = { "sh", "bash" },
			})

			vim.lsp.config("ts_ls", {
				cmd = { "typescript-language-server", "--stdio" },
				filetypes = {
					"javascript",
					"javascriptreact",
					"javascript.jsx",
					"typescript",
					"typescriptreact",
					"typescript.tsx",
				},
				root_markers = { "tsconfig.json", "package.json", ".git" },
			})

			vim.lsp.enable({ "lua_ls", "marksman", "bashls", "ts_ls" })

			-- LSPのキーマップ設定
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local opts = { buffer = args.buf }
					vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts) -- 定義へジャンプ
					vim.keymap.set("n", "gr", vim.lsp.buf.references, opts) -- 参照一覧
					vim.keymap.set("n", "K", vim.lsp.buf.hover, opts) -- ホバー
					vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts) -- リネーム
					vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, opts) -- カーソル位置のエラー詳細をポップアップで表示
					vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts) -- 前のエラーへジャンプ
					vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts) -- 次のエラーへジャンプ
				end,
			})
		end,
	},

	-- コメントアウト (Comment.nvim)
	{
		"numToStr/Comment.nvim",
	},

	-- コードフォーマッタ (conform.nvim)
	{
		"stevearc/conform.nvim",
		cmd = { "ConformInfo" },
		keys = {
			{
				"<leader>lf",
				function()
					require("conform").format({ lsp_fallback = true, async = true, timeout_ms = 500 })
				end,
				mode = { "n", "v" },
				desc = "Format file",
			},
		},
		opts = {
			formatters_by_ft = {
				lua = { "stylua" },
				markdown = { "prettier" },
				javascript = { "prettier" },
				typescript = { "prettier" },
				javascriptreact = { "prettier" },
				typescriptreact = { "prettier" },
				json = { "prettier" },
			},
		},
	},

	-- シンタックスハイライト (Treesitter)
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		main = "nvim-treesitter",
		opts = {
			ensure_installed = {
				"lua",
				"markdown",
				"markdown_inline",
				"bash",
				"vim",
				"vimdoc",
				"javascript",
				"typescript",
				"tsx",
			},
		},
	},

	-- 補完プラグイン (nvim-cmp)
	{
		"hrsh7th/nvim-cmp",
		event = "InsertEnter",
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-path",
			"hrsh7th/cmp-omni",
		},
		config = function()
			local cmp = require("cmp")

			cmp.setup({
				completion = { completeopt = "menu,menuone,noselect" },
				window = {
					completion = cmp.config.window.bordered(),
					documentation = cmp.config.window.bordered(),
				},
				mapping = cmp.mapping.preset.insert({
					["<C-n>"] = cmp.mapping.select_next_item(),
					["<C-p>"] = cmp.mapping.select_prev_item(),
					["<CR>"] = cmp.mapping.confirm({ select = true }),
					["<C-e>"] = cmp.mapping.abort(),
					["<C-Space>"] = cmp.mapping.complete(),
				}),
				sources = cmp.config.sources({
					{
						name = "omni",
						keyword_pattern = [[\%([#$!]\w*\|[\w_]\+\)]],
					},
					{ name = "nvim_lsp" },
					{ name = "path" },
				}),
			})
		end,
	},

	{
		"ibhagwan/fzf-lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		keys = {
			{ "<leader>ff", "<cmd>FzfLua files<cr>", desc = "Find Files" },
			{ "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "Ripgrep (Live Grep)" },
			{ "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
		},
	},

	---@type LazySpec
	{
		"mikavilpas/yazi.nvim",
		version = "*", -- use the latest stable version
		event = "VeryLazy",
		dependencies = {
			{ "nvim-lua/plenary.nvim", lazy = true },
		},
		keys = {
			{
				"<leader>-",
				mode = { "n", "v" },
				"<cmd>Yazi<cr>",
				desc = "Open yazi at the current file",
			},
			{
				"<leader>cw",
				"<cmd>Yazi cwd<cr>",
				desc = "Open the file manager in nvim's working directory",
			},
			{
				"<leader>y",
				"<cmd>Yazi toggle<cr>",
				desc = "Resume the last yazi session",
			},
		},
		---@type YaziConfig | {}
		opts = {
			open_for_directories = false,
			keymaps = {
				show_help = "<f1>",
			},
		},
		init = function()
			vim.g.loaded_netrwPlugin = 1
		end,
	},

	{
		"nanefin/flat.nvim",
		-- dir = "~/.config/nvim/flat.nvim",
		-- dir = "C:/flat.nvim",
		lazy = false,
		opts = {},
	},

	{
		dir = vim.fn.stdpath("config") .. "/lua/visual_counter",
		name = "visual-counter",
		config = function()
			require("visual_counter").setup()
		end,
	},
}
