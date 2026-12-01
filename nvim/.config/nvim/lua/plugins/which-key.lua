return {
  {
    "folke/which-key.nvim",
    opts = {
      win = {
        border = "none",
      },
    },
    config = function(_, opts)
      local wk = require("which-key")
      wk.setup(opts)

      local colors = require("catppuccin.palettes").get_palette()

      vim.api.nvim_set_hl(0, "WhichKeyNormal", { bg = colors.mantle })
      vim.api.nvim_set_hl(0, "WhichKeyBorder", { bg = colors.mantle, fg = colors.mantle })
      vim.api.nvim_set_hl(0, "WhichKeyTitle", { bg = colors.red, fg = colors.crust })
    end,
  },
}
