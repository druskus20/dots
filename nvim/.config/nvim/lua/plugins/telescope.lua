return {
  {
    "nvim-telescope/telescope.nvim",
    keys = {
      { "<C-m>", LazyVim.pick("lsp_workspace_symbols"),   desc = "Lsp Symbols (Root Dir)" },
      { "<C-g>", LazyVim.pick("live_grep"),               desc = "Grep (Root Dir)" },
      -- { "<C-f>", LazyVim.pick("files"),                 desc = "Find Files" },
      { "<C-f>", require("telescope.builtin").find_files, desc = "Find Files (Root Dir)" },
    },
    config = function(_, opts)
      require("telescope").setup(opts)

      -- Apply custom highlights
      local colors = require("catppuccin.palettes").get_palette()

      vim.api.nvim_set_hl(0, "TelescopePromptPrefix", { bg = colors.mantle, fg = colors.peach })
      vim.api.nvim_set_hl(0, "TelescopePromptTitle", { bg = colors.surface1, fg = colors.yellow })
      vim.api.nvim_set_hl(0, "TelescopeResultsTitle", { bg = colors.surface1, fg = colors.yellow })
      vim.api.nvim_set_hl(0, "TelescopeSelection", { bg = colors.surface1, fg = colors.text })
      vim.api.nvim_set_hl(0, "TelescopeResultsDiffAdd", { fg = colors.green })
      vim.api.nvim_set_hl(0, "TelescopeResultsDiffChange", { fg = colors.yellow })
      vim.api.nvim_set_hl(0, "TelescopeResultsDiffDelete", { fg = colors.red })
      vim.api.nvim_set_hl(0, "TelescopeNormal", { bg = colors.mantle })
      vim.api.nvim_set_hl(0, "TelescopeBorder", { bg = colors.mantle, fg = colors.mantle })
      vim.api.nvim_set_hl(0, "TelescopePromptBorder", { bg = colors.mantle, fg = colors.mantle })
      vim.api.nvim_set_hl(0, "TelescopePromptNormal", { bg = colors.mantle, fg = colors.text })
    end,
    opts = function(_, opts)
      local actions = require("telescope.actions")
      opts.defaults = opts.defaults or {}
      opts.defaults.vimgrep_arguments = vim.list_extend(
        require('telescope.config').values.vimgrep_arguments,
        { '--fixed-strings' }
      )
      opts.defaults.mappings = {
        i = {
          ["<C-n>"] = actions.move_selection_next,
          ["<C-p>"] = actions.move_selection_previous,
          ["<C-j>"] = actions.move_selection_next,
          ["<C-k>"] = actions.move_selection_previous,
          ["<C-q>"] = actions.close,
          ["<esc>"] = actions.close,
        },
        n = {
          ["q"] = actions.close,
          ["o"] = actions.close,
        },
      }
    end,
  },
  {
    "druskus20/telescope-scoped-crate.nvim",
    keys = {
      {
        "<C-c>",
        function()
          require("telescope").extensions.scoped_crate.scoped_crate()
        end,
        desc = "Find Files (Scoped crate)"
      },
    },
  },
  {
    "nvim-telescope/telescope.nvim",
    opts = function()
      LazyVim.on_load("telescope.nvim", function()
        require("telescope").load_extension("scoped_crate")
      end)
    end,
  }
}
