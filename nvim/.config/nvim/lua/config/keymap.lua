local function insert_date(format)
  return function()
    vim.api.nvim_put({ os.date(format) }, "c", true, true)
  end
end

vim.keymap.set("n", "<leader>td", insert_date("%Y-%m-%d"), { desc = "Insert date" })
vim.keymap.set("n", "<leader>tt", insert_date("%Y-%m-%d %H:%M:%S"), { desc = "Insert datetime" })

-- for formating the c programs.
--vim.api.nvim_create_autocmd("BufWritePre", {
--  pattern = "*.c",
--  callback = function()
--    vim.cmd("%!clang-format")
--  end,
--})
