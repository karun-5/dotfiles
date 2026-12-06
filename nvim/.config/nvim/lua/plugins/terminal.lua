return {
	"akinsho/toggleterm.nvim",
	version = "*",

	opts = {
		open_mapping = [[<C-\>]],
		direction = "float",

		float_opts = {
			border = "rounded",
			width = function()
				return math.floor(vim.o.columns * 0.8)
			end,
			height = function()
				return math.floor(vim.o.lines * 0.8)
			end,
		},

		insert_mappings = true,
		terminal_mappings = true,
	},

	config = function(_, opts)
		require("toggleterm").setup(opts)

		local Terminal = require("toggleterm.terminal").Terminal
		local terminals = {}

		for i = 1, 9 do
			vim.keymap.set({ "n", "t" }, "<M-" .. i .. ">", function()
				if not terminals[i] then
					terminals[i] = Terminal:new({
						direction = "float",
						hidden = true,
					})
				end

				terminals[i]:toggle()
			end, {
				desc = "Toggle terminal " .. i,
			})
		end

		vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], {
			desc = "Exit terminal mode",
		})
	end,
}
