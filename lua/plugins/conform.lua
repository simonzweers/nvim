return {
	{
		"stevearc/conform.nvim",
		opts = {},
		event = "BufWritePre",
		cmd = "ConformInfo",
		config = function()
			local conform = require("conform")
			conform.setup({
				formatters_by_ft = {
					cpp = { "clang_format" },
					c = { "clang_format" },
					cmake = { "gersemi" },
					rust = { "rustfmt", lsp_format = "fallback" },
					lua = { "stylua" },
					svelte = { "prettier" },
					javascript = { "prettier" },
					typescript = { "prettier" },
					css = { "prettier" },
					systemverilog = { "verible" },
					zig = { "zigfmt" },
				},
				formatters = {
					clang_format = {
						prepend_args = { "--style=file:.clang-format" },
					},
					verible = {
						prepend_args = { "--indentation_spaces=4" },
					},
				},
			})
			vim.api.nvim_create_autocmd("BufWritePre", {
				pattern = "*",
				callback = function(args)
					require("conform").format({ bufnr = args.buf })
				end,
			})
		end,
	},
}
