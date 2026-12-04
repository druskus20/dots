-- nvim-scrollbar v2 config (v2 rejects unknown/v1 options, see docs/migration.md)
return {
  {
    "petertriho/nvim-scrollbar",
    opts = {
      -- highlights are defined in plugins/colorscheme.lua
      -- (v2 needs the canonical Scrollbar*Thumb names, not Scrollbar*Handle)
      set_highlights = false,
      scrollbar = {
        hide_if_all_visible = true,
        throttle_ms = 50, -- v2 default: 16
      },
      marks = {
        Error = { text = { "▪" } },
        Warn = { text = { "▪" } },
        Info = { text = { "▪" } },
        Hint = { text = { "▪" } },
        Cursor = { text = { " " } },
      },
    },
  },
}
