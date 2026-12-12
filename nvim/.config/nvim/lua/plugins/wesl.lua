-- WESL shaders (.wesl). nvim-treesitter has no `wesl` parser: register
-- tree-sitter-wesl as a custom one (then `:TSInstall wesl`, or restart).
vim.filetype.add({ extension = { wesl = "wesl" } })

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "wesl" } },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "TSUpdate",
        callback = function()
          require("nvim-treesitter.parsers").wesl = {
            install_info = {
              url = "https://github.com/webgpu-tools/tree-sitter-wesl",
              queries = "queries/nvim",
            },
          }
        end,
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { wgsl_analyzer = { filetypes = { "wgsl", "wesl" } } } },
  },
}
