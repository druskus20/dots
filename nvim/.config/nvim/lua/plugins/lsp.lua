return {
  --{
  --  "smjonas/inc-rename.nvim",
  --  opts = {
  --    --input_buffer_type = "dressing"
  --  }
  --},
  {
    "stevearc/dressing.nvim",
    opts = {
      select = {
        backend = { "builtin" },
        builtin = {
          min_height = { 0, 0 },
          title_pos = "left",
          border = "single",
          relative = "cursor",
        },
      }
    }
  },
  {
    event = "LspAttach",
    keys = {
      {
        "<C-Y>",
        function()
          local dropbar_utils = require("dropbar.utils")
          local dropbar_api = require("dropbar.api")
          local bar = dropbar_utils.bar.get_current()
          if not bar then
            return
          end
          local components = bar.components
          dropbar_api.pick(#components)
        end,
        desc = "Pick symbols in winbar"
      },
    },
    -- https://github.com/Bekaboo/dropbar.nvim/issues/160
    opts = function()
      local utils = require('dropbar.utils')
      local bar_utils = require('dropbar.utils.bar')
      local api = require('dropbar.api')

      local open_item_and_close_menu = function()
        local menu = utils.menu.get_current()
        local cursor = vim.api.nvim_win_get_cursor(menu.win)
        local entry = menu.entries[cursor[1]]
        -- stolen from https://github.com/Bekaboo/dropbar.nvim/issues/66
        local component = entry:first_clickable(entry.padding.left + entry.components[1]:bytewidth())
        if component then
          menu:click_on(component, nil, 1, 'l')
        end
      end

      local function prev_breadcrumb()
        local menu = utils.menu.get_current()
        if not menu then
          return
        end

        -- Close nested menus
        if menu.prev_menu then
          menu.prev_menu:close()
        end

        local prev_win = menu.prev_win

        -- Get bar and find which component opened this menu
        local bar = bar_utils.get({ win = prev_win })
        if not bar then
          return
        end

        -- Find the index by checking which component has this menu
        local current_idx = nil
        for _, component in ipairs(bar.components) do
          if component.menu == menu then
            current_idx = component._.bar_idx
            break
          end
        end

        if not current_idx or current_idx <= 1 then
          return
        end

        -- Close current menu and pick previous
        menu:close()
        bar:pick(current_idx - 1)
      end


      local function next_breadcrumb()
        local menu = utils.menu.get_current()
        if not menu then
          return
        end

        -- Close nested menus
        if menu.prev_menu then
          menu.prev_menu:close()
        end

        local prev_win = menu.prev_win

        -- Get bar and find which component opened this menu
        local bar = bar_utils.get({ win = prev_win })
        if not bar then
          return
        end

        local maxIdx = #bar.components

        -- Find the index by checking which component has this menu
        local current_idx = nil
        for _, component in ipairs(bar.components) do
          if component.menu == menu then
            current_idx = component._.bar_idx
            break
          end
        end

        if not current_idx or current_idx >= maxIdx then
          return
        end

        -- Close current menu and pick next
        menu:close()
        bar:pick(current_idx + 1)
      end
      local expand_menu = function()
        local menu = utils.menu.get_current()
        if not menu then
          return
        end
        local cursor = vim.api.nvim_win_get_cursor(menu.win)
        local component = menu.entries[cursor[1]]:first_clickable(cursor[2])
        if component then
          menu:click_on(component, nil, 1, 'l')
        end
      end

      return {
        sources = {
          path = {
            preview = false, -- Don't preview files/directories
          },
        },
        menu = {
          preview = true,
          keymaps = {
            ['<C-h>'] = function()
              prev_breadcrumb()
            end,
            ['<C-l>'] = function()
              next_breadcrumb()
            end,
            ['h'] = function()
              prev_breadcrumb()
            end,
            ['l'] = function()
              expand_menu()
            end,
            ['<CR>'] = open_item_and_close_menu,
            ['o'] = open_item_and_close_menu,
          }
        },
      }
    end
  },
  --{
  --  "chrisgrieser/nvim-lsp-endhints",
  --  event = "LspAttach",
  --  opts = {
  --    icons = {
  --      type = "» ",
  --      parameter = "« ",
  --      offspec = " ", -- hint kind not defined in official LSP spec
  --      unknown = " ", -- hint kind is nil
  --    },
  --    autoEnableHints = false,

  --  },
  --},
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      -- Configure LSP servers with long line formatting
      --opts.servers = opts.servers or {}
      --opts.servers.svelte = {
      --  settings = {
      --    svelte = {
      --      plugin = {
      --        html = {
      --          format = {
      --            printWidth = 150,
      --            wrapAttributes = "auto",
      --          }
      --        },
      --        svelte = {
      --          format = {
      --            printWidth = 150
      --          }
      --        }
      --      }
      --    }
      --  }
      --}

      -- NOTE: some mappings are wrapped in "function() ... end" so that they
      -- are correctly overwritten by noice
      -- stylua: ignore
      local builtin = require("telescope.builtin")

      --opts.diagnostics = {
      --  underline = true,
      --  update_in_insert = false,
      --  virtual_text = {
      --    spacing = 4,
      --    source = "if_many",
      --    prefix = "●",
      --    -- this will set set the prefix to a function that returns the diagnostics icon based on the severity
      --    -- prefix = "icons",
      --  },
      --  severity = {
      --    min = vim.diagnostic.severity.ERROR, -- do not show HINT
      --  }
      --  severity_sort = true,
      --  signs = {
      --    text = {
      --      [vim.diagnostic.severity.ERROR] = LazyVim.config.icons.diagnostics.Error,
      --      [vim.diagnostic.severity.WARN] = LazyVim.config.icons.diagnostics.Warn,
      --      [vim.diagnostic.severity.HINT] = LazyVim.config.icons.diagnostics.Hint,
      --      [vim.diagnostic.severity.INFO] = LazyVim.config.icons.diagnostics.Info,
      --    }
      --  }
      --}

      -- Configure custom keymaps for all LSP servers using the new approach
      opts.servers = opts.servers or {}
      opts.servers['*'] = opts.servers['*'] or {}
      opts.servers['*'].keys = {
        { "K",          function() vim.lsp.buf.signature_help() end,       mode = "n",                     desc = "Signature Help", has = "signatureHelp" },
        { "<leader>mh", function() vim.lsp.buf.hover() end,                desc = "Hover" },
        { "H",          function() vim.lsp.buf.hover() end,                desc = "Hover" },
        { "<leader>ms", function() vim.lsp.buf.signature_help() end,       desc = "Signature Help",        has = "signatureHelp" },

        -- Goto actions via Telescope
        { "<leader>mf", builtin.lsp_definitions,                           desc = "Goto De[f]inition",     has = "definition" },
        { "<leader>md", vim.diagnostic.open_float,                         desc = "Line Diagnostics" },
        { "gd",         builtin.lsp_definitions,                           desc = "Goto Definition",       has = "definition" },
        { "<leader>mi", builtin.lsp_implementations,                       desc = "Goto Implementation" },
        { "gi",         builtin.lsp_implementations,                       desc = "Goto Implementation" },
        { "<leader>my", builtin.lsp_type_definitions,                      desc = "Goto T[y]pe Definition" },
        { "gy",         builtin.lsp_type_definitions,                      desc = "Goto T[y]pe Definition" },
        { "<leader>mD", vim.lsp.buf.declaration,                           desc = "Goto Declaration" },
        { "gD",         vim.lsp.buf.declaration,                           desc = "Goto Declaration" },
        ---- Diagnostics (Telescope list instead of just floating window)
        { "<leader>me", builtin.diagnostics,                               desc = "Workspace Diagnostics" },
        { "<leader>mE", function() builtin.diagnostics({ bufnr = 0 }) end, desc = "Buffer Diagnostics" },

        ---- Code actions via Telescope
        { "<leader>ma", vim.lsp.buf.code_action,                           desc = "Code Action",           has = "codeAction",      mode = { "n", "v" } },
        { "<leader>mA", LazyVim.lsp.action.source,                         desc = "Source Action",         has = "codeAction" },

        { "<leader>ml", vim.lsp.codelens.run,                              desc = "Run Codelens",          mode = { "n", "v" },     has = "codeLens" },
        { "<leader>mr", vim.lsp.buf.rename,                                desc = "Rename",                has = "rename" },

        {
          "]]",
          function() Snacks.words.jump(vim.v.count1) end,
          has = "documentHighlight",
          desc = "Next Reference",
          cond = function()
            return
                Snacks.words.is_enabled()
          end
        },
        {
          "[[",
          function() Snacks.words.jump(-vim.v.count1) end,
          has = "documentHighlight",
          desc = "Prev Reference",
          cond = function()
            return
                Snacks.words.is_enabled()
          end
        },
        { "<leader>mF", function() Snacks.rename.rename_file() end, desc = "Rename File", mode = { "n" },    has = { "workspace/didRenameFiles", "workspace/willRenameFiles" } },
        { "<leader>mR", builtin.lsp_references,                     desc = "References",  has = "references" },
      }
      -- BUG: Does not work
      --{
      --  "<leader>mr",
      --  function()
      --    local inc_rename = require("inc_rename")
      --    return ":IncRename"
      --  end,
      --  desc = "Rename (inc)",
      --  has = "rename"
      --},
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = {
        enabled = false,
      },
      diagnostics = {
        virtual_text = {
          severity = {
            min = vim.diagnostic.severity.ERROR,
          },
        }
      },
    }
  },
}



-- try: https://github.com/Saghen/blink.cmp?tab=readme-ov-file#compared-to-nvim-cmp
