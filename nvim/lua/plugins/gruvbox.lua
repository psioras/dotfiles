-- ~/.config/nvim/lua/plugins/gruvbox.lua
return {
  {
    "ellisonleao/gruvbox.nvim",
    lazy = true, -- loads when you switch to it (:colorscheme gruvbox)
    priority = 1000, -- if it ever becomes your default, load it before other plugins
    opts = {
      terminal_colors = true, -- apply the palette to :terminal
      undercurl = true,
      underline = true,
      bold = true,
      italic = {
        strings = false,
        emphasis = true,
        comments = true,
        operators = false,
        folds = true,
      },
      strikethrough = true,
      invert_selection = false, -- true = reverse-video visual selection
      invert_signs = false, -- invert git/diagnostic signs in the sign column
      invert_tabline = false,
      inverse = true, -- invert background for search, diffs, statuslines, errors
      contrast = "", -- "hard", "soft", or "" (medium)
      dim_inactive = false, -- dim non-focused windows
      transparent_mode = false, -- true = use your terminal's background

      -- Change base palette colors (applies everywhere they're used)
      palette_overrides = {
        -- dark0 = "#1d2021",    -- e.g. force a darker background
        -- bright_green = "#a9b665",
      },

      -- Override specific highlight groups
      overrides = {
        SignColumn = { bg = "NONE" }, -- blend sign column with background
        Comment = { fg = "#928374", italic = true },
        -- CursorLine = { bg = "#32302f" },
        -- ["@function"] = { fg = "#fabd2f", bold = true },
      },
    },
  },
}
