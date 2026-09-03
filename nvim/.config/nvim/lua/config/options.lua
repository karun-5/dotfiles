local options = {
  backup = false,
  clipboard = "unnamedplus",
  cmdheight = 2,
  completeopt = { "menuone", "noselect" },
  conceallevel = 0,
  hlsearch = true,
  incsearch = true,
  ignorecase = true,
  readonly = false,
  encoding = "utf-8",
  mouse = "a",
  pumheight = 10,
  showmode = false,
  showtabline = 2,
  autoindent = true,
  smartindent = true,
  smartcase = true,
  splitbelow = true,
  splitright = true,
  swapfile = true,
  termguicolors = true,
  timeoutlen = 1000,
  undofile = true,
  updatetime = 400,
  writebackup = false,
  expandtab = true,
  shiftwidth = 2,
  tabstop = 2,
  cursorline = false,
  number = true,
  relativenumber = true,
  numberwidth = 4,
  signcolumn = "yes",
  wrap = true,
  linebreak = true,
  breakindent = true,
  scrolloff = 4,
  sidescrolloff = 4,
  foldenable = true,
  foldlevel = 90,
  foldcolumn = "2",
  wildmenu = true,
  wildmode = { "longest", "full" },
}

for k, v in pairs(options) do
  vim.opt[k] = v
end

vim.opt.shortmess:append "c"

vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    local ok = pcall(vim.treesitter.get_parser)
    if ok then
      vim.opt_local.foldmethod = "expr"
      vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    else
      vim.opt_local.foldmethod = "indent"
    end
    vim.opt_local.foldlevel = 99
  end,
})
