local ls = require("luasnip")
local s, i, f = ls.snippet, ls.insert_node, ls.function_node
local fmt = require("luasnip.extras.fmt").fmt

local function guard()
	return (vim.fn.expand("%:t"):upper():gsub("[^%w]", "_"))
end

return {
	s(
		"guard",
		fmt(
			[[
#ifndef {}
#define {}

{}

#endif /* {} */]],
			{ f(guard), f(guard), i(0), f(guard) }
		)
	),
}
