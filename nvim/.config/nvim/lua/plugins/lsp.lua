return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"mason-org/mason.nvim",
		"mason-org/mason-lspconfig.nvim",
		"hrsh7th/nvim-cmp",
		"hrsh7th/cmp-nvim-lsp",
		--		"saadparwaiz1/cmp_luasnip",
		"L3MON4D3/LuaSnip",
	},
	config = function()
		-- ✅ import your modules
		local core = require("lsp.core")
		local servers = require("lsp.servers")

		-- ============================
		-- Mason Setup
		-- ============================
		require("mason").setup()

		require("mason-lspconfig").setup({
			ensure_installed = vim.tbl_keys(servers), -- ✅ dynamic
			automatic_installation = true,
		})

		-- ============================
		-- Enable servers
		-- ============================
		for server, config in pairs(servers) do
			config = vim.tbl_deep_extend("force", {
				on_attach = core.on_attach,
				capabilities = core.capabilities,
			}, config)

			vim.lsp.config(server, config)
			vim.lsp.enable(server)
		end

		-- ============================
		-- nvim-cmp Setup (unchanged)
		-- ============================
		local cmp = require("cmp")
		local luasnip = require("luasnip")

		--		require("luasnip.loaders.from_vscode").lazy_load({
		--			paths = { vim.fn.stdpath("config") .. "snippets/friendly-snippets" },
		--		})

		cmp.setup({
			snippet = {
				expand = function(args)
					luasnip.lsp_expand(args.body)
				end,
			},
			mapping = cmp.mapping.preset.insert({
				["<C-Space>"] = cmp.mapping.complete(),
				["<CR>"] = cmp.mapping.confirm({ select = true }),
				["<Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_next_item()
					elseif luasnip.expand_or_jumpable() then
						luasnip.expand_or_jump()
					else
						fallback()
					end
				end, { "i", "s" }),
				["<S-Tab>"] = cmp.mapping(function(fallback)
					if cmp.visible() then
						cmp.select_prev_item()
					elseif luasnip.jumpable(-1) then
						luasnip.jump(-1)
					else
						fallback()
					end
				end, { "i", "s" }),
			}),
			sources = {
				{ name = "nvim_lsp" },
				{ name = "luasnip" },
				{ name = "buffer" },
				{ name = "path" },
			},
		})
	end,
}
