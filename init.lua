vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4      -- Number of visual spaces per TAB
vim.opt.softtabstop = 4  -- Number of spaces in tab when editing
vim.opt.shiftwidth = 4   -- Number of spaces to use for autoindent
vim.opt.expandtab = true -- Tabs are spaces
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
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

vim.g.mapleader = " "
vim.opt.splitright = true
vim.opt.splitbelow = true

local function empty_unnamed(buf)
	return vim.bo[buf].buftype == ""
		and not vim.bo[buf].modified
		and vim.api.nvim_buf_get_name(buf) == ""
		and vim.api.nvim_buf_line_count(buf) == 1
		and vim.fn.getbufline(buf, 1)[1] == ""
end

vim.api.nvim_create_autocmd("BufHidden", {
	callback = function(ev)
		if empty_unnamed(ev.buf) then
			vim.bo[ev.buf].buflisted = false
		end
	end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		local event = vim.v.event
		if event.operator == "y" and event.regname == "" then
			vim.fn.setreg("+", event.regcontents, event.regtype)
		end
	end,
})

local function close_buffer(buf)
	if vim.bo[buf or 0].buftype == "" then
		require("mini.bufremove").delete(buf)
	end
end

local plugins = {
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		opts = {},
	},
	{
		"hrsh7th/nvim-cmp",
		event = "InsertEnter",
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"windwp/nvim-autopairs",
		},
		config = function()
			local cmp = require("cmp")
			cmp.setup({
				snippet = {
					expand = function(args)
						vim.snippet.expand(args.body)
					end,
				},
				mapping = cmp.mapping.preset.insert({
					["<C-Space>"] = cmp.mapping.complete(),
					["<C-n>"] = cmp.mapping.select_next_item(),
					["<C-p>"] = cmp.mapping.select_prev_item(),
					["<C-e>"] = cmp.mapping.abort(),
					["<CR>"] = cmp.mapping.confirm({ select = false }),
				}),
				sources = cmp.config.sources({
					{ name = "nvim_lsp" },
					{ name = "path" },
				}, {
					{ name = "buffer" },
				}),
			})
			cmp.event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
		end,
	},
	{ "bluz71/vim-moonfly-colors", name = "moonfly", lazy = false, priority = 1000 },
	{ "catppuccin/nvim", name = "catppuccin", priority = 1000 },
	{
		"akinsho/toggleterm.nvim",
		opts = {
			direction = "horizontal",
			open_mapping = { "<C-/>", "<C-_>", "<C-->" },
			persist_mode = false,
		},
	},
	{
		"akinsho/bufferline.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons", "nvim-mini/mini.bufremove" },
		opts = {
			options = {
				offsets = { { filetype = "neo-tree", text = "Neo-tree" } },
				custom_filter = function(buf)
					return not empty_unnamed(buf)
				end,
				close_command = close_buffer,
				right_mouse_command = close_buffer,
			},
		},
	},
	{
		"luckasRanarison/nvim-devdocs",
		dependencies = { "nvim-telescope/telescope.nvim", "nvim-treesitter/nvim-treesitter" },
		opts = {
			after_open = function(buf)
				vim.keymap.set("n", "q", "<Cmd>bdelete<CR>", { buffer = buf })
			end,
		},
	},
	{
		"nvim-telescope/telescope.nvim",
		version = "*",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
	},
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
	},
	{
		"nvim-neo-tree/neo-tree.nvim",
		branch = "v3.x",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"MunifTanjim/nui.nvim",
			"nvim-tree/nvim-web-devicons",
		},
		lazy = false,
		opts = {
			close_if_last_window = true,
			filesystem = { bind_to_cwd = false },
		},
	},
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
	},
	{
		"mason-org/mason.nvim",
		opts = {},
	},
	{
		"mason-org/mason-lspconfig.nvim",
		opts = {
			ensure_installed = {
				"lua_ls",
				"gopls",
				"clangd",
				"jdtls@v1.63.0",
				"ts_ls",
			},
		},
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"neovim/nvim-lspconfig",
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function(_, opts)
			vim.lsp.config("*", {
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
			})
			require("mason-lspconfig").setup(opts)
		end,
	},
	{
		"MeanderingProgrammer/render-markdown.nvim",
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"nvim-tree/nvim-web-devicons",
		},
		opts = {},
	},
	{ "nvim-telescope/telescope-ui-select.nvim" },
	{
		"nvimtools/none-ls.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvimtools/none-ls-extras.nvim",
		},
		config = function()
			local nls = require("null-ls")
			local fmt = nls.builtins.formatting
			nls.setup({
				sources = {
					fmt.stylua,
					fmt.google_java_format,
					fmt.gofumpt,
					fmt.clang_format.with({ filetypes = { "c", "cpp" } }),
					fmt.prettier,
					require("none-ls.diagnostics.eslint_d"),
				},
			})
		end,
	},
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = { "mason-org/mason.nvim" },
		opts = {
			ensure_installed = {
				"stylua",
				"google-java-format",
				"gofumpt",
				"clang-format",
				"prettier",
				"eslint_d",
			},
		},
	},
}
require("lazy").setup(plugins)
vim.cmd([[colorscheme catppuccin]])

local builtin = require("telescope.builtin")

local function ensure_treesitter_cli()
	if vim.fn.executable("tree-sitter") == 1 then
		return true
	end

	local registry = require("mason-registry")
	registry.refresh()

	local package = registry.get_package("tree-sitter-cli")
	local finished = false

	package:install({}, function()
		finished = true
	end)

	vim.wait(300000, function()
		return finished
	end, 100)

	return vim.fn.executable("tree-sitter") == 1
end

if ensure_treesitter_cli() then
	local treesitter = require("nvim-treesitter")

	local languages = {
		"html",
		"lua",
		"javascript",
		"c",
		"java",
		"go",
		"markdown",
		"markdown_inline",
	}

	treesitter.install(languages):wait(300000)
	treesitter.update(languages):wait(300000)

	vim.api.nvim_create_autocmd("FileType", {
		pattern = {
			"lua",
			"javascript",
			"c",
			"java",
			"go",
			"markdown",
		},
		callback = function(args)
			vim.treesitter.start(args.buf)
		end,
	})
else
	vim.notify("Tree-sitter CLI installation failed. See :MasonLog", vim.log.levels.ERROR)
end

require("lualine").setup({ options = { globalstatus = false } })

local telescope = require("telescope")
local themes = require("telescope.themes")

telescope.setup({
	extensions = {
		["ui-select"] = {
			themes.get_dropdown({
				layout_config = {
					width = 0.45,
					height = 0.35,
					prompt_position = "top",
				},
				borderchars = {
					"─",
					"│",
					"─",
					"│",
					"╭",
					"╮",
					"╯",
					"╰",
				},
				previewer = false,
				prompt_prefix = " 󰍉  ",
				selection_caret = "❯ ",
			}),
		},
	},
})

telescope.load_extension("ui-select")

local map = vim.keymap.set

vim.diagnostic.config({
	virtual_text = { source = "if_many" },
	signs = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = { border = "rounded", source = true },
})

map("n", "gl", function()
	vim.diagnostic.open_float(nil, { scope = "line" })
end, { desc = "Show line diagnostics" })
map("n", "<leader>cd", function()
	vim.diagnostic.open_float(nil, { scope = "line" })
end, { desc = "Show line diagnostics" })
map("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })
map("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
map("n", "<leader>xx", builtin.diagnostics, { desc = "Search workspace diagnostics" })
map("n", "<leader>xq", vim.diagnostic.setqflist, { desc = "Diagnostics in quickfix" })

for _, dir in ipairs({ "h", "j", "k", "l" }) do
	map({ "n", "t" }, "<C-" .. dir .. ">", "<Cmd>wincmd " .. dir .. "<CR>")
end
map("t", "<Esc><Esc>", [[<C-\><C-n>]])
map("n", "<leader>e", "<Cmd>Neotree toggle filesystem reveal_force_cwd left<CR>")
local function focus_tree_or_editor()
	if vim.bo.filetype == "neo-tree" then
		vim.cmd.wincmd("l")
	else
		vim.cmd("Neotree focus filesystem reveal_force_cwd left")
	end
end
map("n", "<leader>E", focus_tree_or_editor, { desc = "Focus Neo-tree or editor" })
map("n", "<leader>wl", focus_tree_or_editor, { desc = "Focus Neo-tree or editor" })
map("n", "<leader>wh", function()
	vim.cmd.wincmd(vim.bo.filetype == "neo-tree" and "l" or "h")
end, { desc = "Focus editor or left window" })
map("n", "<leader>wj", "<Cmd>wincmd j<CR>", { desc = "Window below" })
map("n", "<leader>wk", "<Cmd>wincmd k<CR>", { desc = "Window above" })
map("n", "<leader>ww", "<Cmd>wincmd p<CR>", { desc = "Previous window" })
map("n", "<leader>|", "<Cmd>vsplit<CR>")
map("n", "<leader>-", "<Cmd>split<CR>")
map("n", "<leader>wd", "<Cmd>close<CR>")

map("n", "H", "<Cmd>BufferLineCyclePrev<CR>")
map("n", "L", "<Cmd>BufferLineCycleNext<CR>")
map("n", "<leader>bb", "<C-^>")
map("n", "<leader>bd", close_buffer)
map("n", "<leader>bo", "<Cmd>BufferLineCloseOthers<CR>")

map("n", "<leader>f", builtin.find_files)
map("n", "<leader>fg", builtin.live_grep)
map("n", "<leader>fb", builtin.buffers)
local docs = { java = "openjdk-21", lua = "lua-5.1", javascriptreact = "javascript", typescriptreact = "typescript" }
map("n", "<leader>fd", function()
	local ft = vim.bo.filetype
	vim.cmd.DevdocsOpen(docs[ft] or ft)
end)
map("n", "<leader>fs", builtin.lsp_document_symbols)
map("n", "<leader>fS", builtin.lsp_dynamic_workspace_symbols)

map("n", "K", vim.lsp.buf.hover)
map("n", "gd", builtin.lsp_definitions)
map("n", "gi", builtin.lsp_implementations)
map("n", "gD", vim.lsp.buf.declaration)
map("n", "<leader>rn", vim.lsp.buf.rename)
map("n", "<leader>ca", vim.lsp.buf.code_action)
map("n", "<leader>cl", function()
	vim.lsp.buf.format({ name = "null-ls" })
end)
map("n", "<leader>cf", vim.lsp.buf.format)
