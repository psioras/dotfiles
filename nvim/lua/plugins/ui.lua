return {
  {
    "nvim-telescope/telescope.nvim",
    optional = true,
    opts = {
      defaults = {
        -- Neovim expresses opacity as transparency: 10 = 90% opaque.
        winblend = 10,
      },
    },
  },

  {
    "folke/snacks.nvim",
    opts = {
      scroll = { enabled = true },
      -- Show dotfiles and gitignored files (.env, etc.) in the <leader>e explorer.
      picker = {
        sources = {
          explorer = { hidden = true, ignored = true },
        },
      },
      styles = {
        notification = { wo = { winblend = 10 } },
        notification_history = { wo = { winblend = 10 } },
      },
    },
  },
}
