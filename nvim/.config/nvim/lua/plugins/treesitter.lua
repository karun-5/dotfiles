return {
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  dev = false,
  config = function()
    require("nvim-treesitter.config").setup({
      ensure_installed = {
        "c",
        "java",
        "lua",
        "python",
        "javascript",
        "typescript",
        "tsx",
        "jsx",
        "html",
        "css",
        "vim",
        "pyright",
        "black",
        "black-client",
      },
      highlight = { enabled = true },
      indent = { enabled = true },
      auto_install = true,
    })
  end,
}
