return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" }, -- lazy load on save
	config = function()
		local conform = require("conform")

		conform.setup({
			formatters_by_ft = {
				lua = { "stylua" },
				python = { "black" },
				javascript = { "prettier" },
				typescript = { "prettier" },
				html = { "prettier" },
				css = { "prettier" },
				json = { "prettier" },
				c = { "clang_format" }, -- optional (you already have clangd)
			},

			-- fallback to LSP if formatter not found
			format_on_save = {
				timeout_ms = 1000,
				lsp_fallback = true,
			},
		})
	end,
}
