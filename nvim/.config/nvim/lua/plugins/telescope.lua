return {
  "nvim-telescope/telescope.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  module = "telescope",

  config = function ()
    require("telescope").setup({})

    local builtin = require("telescope.builtin")

    vim.keymap.set("n", "<leader>fg", builtin.git_files, {desc = "Find Git files"})
    vim.keymap.set("n", "<leader>fr", builtin.live_grep, {desc = "Grep (search text)"})
    vim.keymap.set("n", "<leader>ff", builtin.find_files, {desc = "Find files"})
    vim.keymap.set("n", "<leader>fb", builtin.buffers, {desc = "Buffers"})
    vim.keymap.set("n", "<leader>fh", ":Telescope find_files hidden=true <CR>", { desc = "Find hidden files" })

  end
}

