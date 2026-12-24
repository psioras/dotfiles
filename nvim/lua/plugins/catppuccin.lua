return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = true,
    opts = {
      flavour = "mocha",
      background = {
        dark = "mocha",
        light = "mocha",
      },
      transparent_background = false,
      term_colors = true,
      integrations = {
        blink_cmp = true,
        gitsigns = true,
        mason = true,
        native_lsp = {
          enabled = true,
        },
        neotree = true,
        noice = true,
        snacks = true,
        treesitter = true,
        treesitter_context = true,
        which_key = true,
      },
    },
  },
}
