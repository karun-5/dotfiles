vim.g.mapleader = " "
vim.g.maplocalleader = " "
require "config.options"
require "config.keymap"

-- bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

if vim.env.TERM == "linux" then
  vim.opt.guicursor = "n-v-c:underline,i-ci-ve:underline,r-cr:underline,o:underline"
  vim.opt.background = "dark"
  vim.cmd("colorscheme desert")
end

if vim.fn.exists("$TMUX") == 1 then
  vim.opt.termguicolors = true
end

require("lazy").setup("plugins")
