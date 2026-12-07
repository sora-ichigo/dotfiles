return {
  {
    "folke/tokyonight.nvim",
    opts = {
      on_highlights = function(hl, c)
        hl.WinSeparator = { fg = c.dark5, bold = true }
        hl.VertSplit = { fg = c.dark5 }
      end,
    },
  },
}
