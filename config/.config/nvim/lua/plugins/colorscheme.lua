local abyssal_trench = function()
  return {
    bg = "#06101a",
    bg_dark = "#040b13",
    bg_dark1 = "#03080e",
    bg_highlight = "#0e1c29",
    blue = "#6dabdd",
    blue0 = "#1d4a6b",
    blue1 = "#4a90c9",
    blue2 = "#3fbdc9",
    blue5 = "#64d5df",
    blue6 = "#dcebf3",
    blue7 = "#143349",
    comment = "#56717f",
    cyan = "#64d5df",
    dark3 = "#47606f",
    dark5 = "#6b8594",
    fg = "#b8cdd9",
    fg_dark = "#9db4c2",
    fg_gutter = "#1d3141",
    green = "#74dcb2",
    green1 = "#4fe3c1",
    green2 = "#52c79a",
    magenta = "#ab95dc",
    magenta2 = "#9179c9",
    orange = "#e8a06a",
    purple = "#c3a6e6",
    red = "#f18787",
    red1 = "#e26a6a",
    teal = "#4fe3c1",
    terminal_black = "#47606f",
    yellow = "#e6ca7f",
    git = {
      add = "#52c79a",
      change = "#4a90c9",
      delete = "#e26a6a",
    },
  }
end

return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "abyssal",
      on_highlights = function(hl, c)
        hl.WinSeparator = { fg = c.dark5, bold = true }
        hl.VertSplit = { fg = c.dark5 }
        hl.Cursor = { fg = c.bg, bg = c.green1 }
      end,
    },
    config = function(_, opts)
      require("tokyonight.colors").styles.abyssal = abyssal_trench
      require("tokyonight").setup(opts)
    end,
  },
}
