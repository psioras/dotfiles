return {
  "sainnhe/gruvbox-material",
  lazy = false,
  priority = 1000,
  init = function()
    vim.api.nvim_create_autocmd("ColorScheme", {
      pattern = "gruvbox-material",
      callback = function()
        local bg = "#504945" -- gruvbox bg2; try "#665c54" if you want it stronger
        vim.api.nvim_set_hl(0, "CursorLine", { bg = bg })
        vim.api.nvim_set_hl(0, "SnacksPickerListCursorLine", { bg = bg })
        -- gitsigns blame defaults to NonText (#5a524c), invisible on the cursorline bg above
        vim.api.nvim_set_hl(0, "GitSignsCurrentLineBlame", { fg = "#a89984", italic = true }) -- gruvbox fg4
      end,
    })
  end,
  config = function()
    vim.g.gruvbox_material_background = "medium"
    vim.g.gruvbox_material_better_performance = 1
  end,
}
