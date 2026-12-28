-- Prompt for (and override) the arguments of the selected configuration
local function get_args(config)
	local default = ""
	if type(config.args) == "table" then
		default = table.concat(config.args, " ")
	elseif type(config.args) == "string" then
		default = config.args
	end
	config = vim.deepcopy(config)
	config.args = function()
		return require("dap.utils").splitstr(vim.fn.input("Run with args: ", default))
	end
	return config
end

return {
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"rcarriga/nvim-dap-ui",
			-- inline variable values next to the code while debugging
			{ "theHamsta/nvim-dap-virtual-text", opts = {} },
		},
		-- stylua: ignore
		keys = {
			{ "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, desc = "Breakpoint Condition" },
			{ "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
			{ "<leader>dL", function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: ")) end, desc = "Log Point" },
			{ "<leader>dx", function() require("dap").clear_breakpoints() end, desc = "Clear Breakpoints" },
			{ "<leader>dv", function() require("dap").list_breakpoints(); vim.cmd("copen") end, desc = "List Breakpoints" },
			{ "<leader>dc", function() require("dap").continue() end, desc = "Run/Continue" },
			{ "<leader>da", function() require("dap").continue({ before = get_args }) end, desc = "Run with Args" },
			{ "<leader>dR", function() require("dap").restart() end, desc = "Restart" },
			{ "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to Cursor" },
			{ "<leader>dg", function() require("dap").goto_() end, desc = "Go to Line (No Execute)" },
			{ "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
			{ "<leader>dj", function() require("dap").down() end, desc = "Down" },
			{ "<leader>dk", function() require("dap").up() end, desc = "Up" },
			{ "<leader>dl", function() require("dap").run_last() end, desc = "Run Last" },
			{ "<leader>do", function() require("dap").step_out() end, desc = "Step Out" },
			{ "<leader>dO", function() require("dap").step_over() end, desc = "Step Over" },
			{ "<leader>dP", function() require("dap").pause() end, desc = "Pause" },
			{ "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
			{ "<leader>ds", function() require("dap").session() end, desc = "Session" },
			{ "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
			{ "<leader>dw", function() require("dap.ui.widgets").hover() end, desc = "Widgets" },
			-- VS Code style function keys
			{ "<F5>", function() require("dap").continue() end, desc = "Debug: Run/Continue" },
			{ "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: Toggle Breakpoint" },
			{ "<F10>", function() require("dap").step_over() end, desc = "Debug: Step Over" },
			{ "<F11>", function() require("dap").step_into() end, desc = "Debug: Step Into" },
			{ "<S-F11>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
		},
		config = function()
			local dap = require("dap")

			pcall(function()
				require("which-key").add({ { "<leader>d", group = "debug" } })
			end)

			-- Breakpoint / stopped-line signs
			local signs = {
				DapBreakpoint = { text = "●", texthl = "DiagnosticError" },
				DapBreakpointCondition = { text = "◆", texthl = "DiagnosticWarn" },
				DapBreakpointRejected = { text = "○", texthl = "DiagnosticHint" },
				DapLogPoint = { text = "◈", texthl = "DiagnosticInfo" },
				DapStopped = { text = "▶", texthl = "DiagnosticOk", linehl = "CursorLine" },
			}
			for name, sign in pairs(signs) do
				vim.fn.sign_define(name, sign)
			end

			-- Adapters
			-- GDB's built-in DAP support needs GDB >= 14
			dap.adapters.gdb = {
				id = "gdb",
				type = "executable",
				command = "gdb",
				args = { "--interpreter=dap", "--quiet" },
			}
			-- Optional: codelldb (install with Mason), used only if it is on PATH
			local have_codelldb = vim.fn.executable("codelldb") == 1
			if have_codelldb then
				dap.adapters.codelldb = {
					type = "server",
					port = "${port}",
					executable = { command = "codelldb", args = { "--port", "${port}" } },
				}
			end

			-- Configurations
			local function prompt_program()
				local path = vim.fn.input({
					prompt = "Path to executable: ",
					default = vim.fn.getcwd() .. "/",
					completion = "file",
				})
				return path ~= "" and path or dap.ABORT
			end

			local function prompt_args()
				return require("dap.utils").splitstr(vim.fn.input({ prompt = "Arguments: " }))
			end

			local function native_configs(adapter, label)
				return {
					{
						name = "Run executable (" .. label .. ")",
						type = adapter,
						request = "launch",
						program = prompt_program,
						cwd = "${workspaceFolder}",
					},
					{
						name = "Run executable with arguments (" .. label .. ")",
						type = adapter,
						request = "launch",
						program = prompt_program,
						args = prompt_args,
						cwd = "${workspaceFolder}",
					},
					{
						name = "Attach to process (" .. label .. ")",
						type = adapter,
						request = "attach",
						pid = require("dap.utils").pick_process,
					},
				}
			end

			local configs = native_configs("gdb", "GDB")
			if have_codelldb then
				vim.list_extend(configs, native_configs("codelldb", "LLDB"))
			end
			-- Same native configs for every language you debug with GDB/LLDB
			for _, ft in ipairs({ "c", "cpp", "rust", "zig" }) do
				dap.configurations[ft] = vim.deepcopy(configs)
			end

			-- Let .vscode/launch.json entries of these adapter types show up for these filetypes
			local vscode = require("dap.ext.vscode")
			for _, adapter in ipairs({ "gdb", "codelldb", "cppdbg" }) do
				vscode.type_to_filetypes[adapter] = { "c", "cpp", "rust", "zig" }
			end
		end,
	},
	{
		"rcarriga/nvim-dap-ui",
		dependencies = {
			"nvim-neotest/nvim-nio",
			"mfussenegger/nvim-dap",
		},
		-- stylua: ignore
		keys = {
			{ "<leader>du", function() require("dapui").toggle({}) end, desc = "Dap UI" },
			{ "<leader>de", function() require("dapui").eval() end, desc = "Eval", mode = { "n", "v" } },
		},
		opts = {
			floating = { border = "rounded" },
		},
		config = function(_, opts)
			local dap = require("dap")
			local dapui = require("dapui")
			dapui.setup(opts)
			dap.listeners.after.event_initialized["dapui_config"] = function()
				dapui.open({})
			end
			-- No listener closes the UI on exit, so the program output stays visible.
			-- Close it manually with <leader>du.
		end,
	},
}
