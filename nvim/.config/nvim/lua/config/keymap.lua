local function insert_date(format)
  return function()
    vim.api.nvim_put({ os.date(format) }, "c", true, true)
  end
end

-- to insert date and time
vim.keymap.set("n", "<leader>td", insert_date("%Y-%m-%d"), { desc = "Insert date" })
vim.keymap.set("n", "<leader>tt", insert_date("%Y-%m-%d %H:%M:%S"), { desc = "Insert datetime" })

-- for the purpost of transparency.
vim.keymap.set("n", "<leader>ut", function()
  vim.g.transparent = not vim.g.transparent

  require("tokyonight").setup({
    style = "storm",
    transparent = vim.g.transparent,
    terminal_colors = true,
    styles = {
      comments = { italic = true },
      keywords = { italic = true },
    },
    sidebars = { "qf", "help", "terminal", "lazy" },
  })

  vim.cmd.colorscheme("tokyonight-night")
end, { desc = "Toggle terminal transparency" })

-- for the toogling of the sidebars (neo tree)
vim.keymap.set("n", "<leader>e", ":Neotree toggle<CR>", { silent = true })

-- for reloading the lsp (usefull fo pyright and other config reload)
vim.keymap.set("n", "<leader>R", ":LspRestart<CR>", { silent = true })


-- ToggleTerm keymaps

local terminals = {}

for i = 1, 9 do
  vim.keymap.set({ "n", "t" }, "<M-" .. i .. ">", function()
    local Terminal = require("toggleterm.terminal").Terminal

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

-- Exit terminal mode without closing the terminal
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], {
  desc = "Exit terminal mode",
})
