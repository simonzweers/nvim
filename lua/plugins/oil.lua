return {
	"stevearc/oil.nvim",
	---@module 'oil'
	---@type oil.SetupOpts
	opts = {
		float = {
			padding = 1,
			max_height = 0.3,
			max_width = 0.3,
		},
	},
	-- Optional dependencies
	dependencies = {
		{ "nvim-mini/mini.icons", opts = {} },
	},
	-- dependencies = { "nvim-tree/nvim-web-devicons" }, -- use if you prefer nvim-web-devicons
	-- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.
	lazy = false,
	config = function()
		require("oil").setup({
			float = {
				padding = 1,
				max_height = 0.7,
				max_width = 0.7,
				border = "border",
			},
		})

		vim.keymap.set("n", "=", "<CMD>Oil --float<CR>", { desc = "Open parent directory" })
	end,
}
