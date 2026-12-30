local function in_prose()
	if vim.tbl_contains({ "markdown", "text", "gitcommit" }, vim.bo.filetype) then
		return true
	end
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local ok, node = pcall(vim.treesitter.get_node, { pos = { row - 1, math.max(col - 1, 0) } })
	return ok and node ~= nil and node:type():find("comment") ~= nil
end

return {
	{
		"L3MON4D3/LuaSnip",
		version = "v2.*",
		dependencies = { "rafamadriz/friendly-snippets" },
		config = function()
			local luasnip = require("luasnip")
			luasnip.config.set_config({ enable_autosnippets = true })
			require("luasnip.loaders.from_vscode").lazy_load()
			require("luasnip.loaders.from_lua").lazy_load({ paths = vim.fn.stdpath("config") .. "/luasnippets" })

			-- Kept from your old config. blink's keymaps below use "fallback",
			-- so these still work when the completion menu is closed.
			vim.keymap.set({ "i" }, "<C-L>", function()
				luasnip.expand()
			end, { silent = true })
			vim.keymap.set({ "i", "s" }, "<C-K>", function()
				luasnip.jump(1)
			end, { silent = true })
			vim.keymap.set({ "i", "s" }, "<C-J>", function()
				luasnip.jump(-1)
			end, { silent = true })
		end,
	},
	{
		"saghen/blink.cmp",
		version = "1.*", -- prebuilt fuzzy-matcher binary, no Rust toolchain needed
		event = "InsertEnter",
		dependencies = {
			"L3MON4D3/LuaSnip",
			"folke/lazydev.nvim",
		},
		---@module 'blink.cmp'
		---@type blink.cmp.Config
		opts = {
			-- fuzzy = { sorts = { "exact", "score", "sort_text" } },
			snippets = { preset = "luasnip" },

			keymap = {
				preset = "default",

				["<C-p>"] = { "select_prev", "fallback" },
				["<C-n>"] = { "select_next", "fallback" },
				["<C-k>"] = { "select_prev", "fallback" },
				["<C-j>"] = { "select_next", "fallback" },

				["<C-u>"] = { "scroll_documentation_down", "fallback" },
				["<C-b>"] = { "scroll_documentation_up", "fallback" },

				["<CR>"] = { "accept", "fallback" },
				["<Tab>"] = { "snippet_forward", "fallback" },
				["<S-Tab>"] = { "snippet_backward", "fallback" },
				["<C-h>"] = { "show_signature", "hide_signature", "fallback" },
			},

			completion = {
				list = { selection = { preselect = true } }, -- like confirm({ select = true })
				menu = {
					border = "rounded",
					auto_show = function()
						return not in_prose()
					end,
				},
				documentation = {
					auto_show = true, -- nvim-cmp shows docs by default, blink doesn't
					window = { border = "rounded" },
				},
				trigger = {
					show_on_insert = true, -- open the menu when entering insert mode
				},
			},

			-- replaces the nvim_lsp_signature_help source
			signature = {
				enabled = true,
				trigger = {
					enabled = true,
					show_on_insert = true, -- show when entering insert mode inside a call
					show_on_insert_on_trigger_character = true,
					show_on_trigger_character = true, -- ( and ,
					show_on_keyword = true, -- keep it updated while typing arguments
				},
				window = {
					border = "rounded",
					show_documentation = false, -- compact: signature only
				},
			},

			sources = {
				default = { "lsp", "snippets", "buffer", "path", "lazydev" },
				providers = {
					buffer = { min_keyword_length = 3 },
					lazydev = {
						name = "LazyDev",
						module = "lazydev.integrations.blink",
						score_offset = 100,
					},
				},
			},
		},
	},
}
