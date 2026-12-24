-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Copy a Visual-mode selection to the Windows clipboard from inside Herdr.
-- Keep Ctrl-C unchanged in Normal/Insert/Terminal modes so interrupts still work.
vim.keymap.set("x", "<C-c>", '"+y', { desc = "Copy selection to system clipboard" })

-- Jump anywhere without leaving nvim (see config/open.lua; also on the dashboard as R / O).
vim.keymap.set("n", "<leader>R", function() require("config.open").remote() end, { desc = "Open remote (ssh)" })
vim.keymap.set("n", "<leader>O", function() require("config.open")["local"]() end, { desc = "Open local (~)" })

if vim.g.neovide then
  vim.g.neovide_scale_factor = 1.0

  vim.keymap.set("n", "<C-=>", function()
    vim.g.neovide_scale_factor = vim.g.neovide_scale_factor * 1.1
  end, { desc = "Zoom in" })

  vim.keymap.set("n", "<C-->", function()
    vim.g.neovide_scale_factor = vim.g.neovide_scale_factor / 1.1
  end, { desc = "Zoom out" })

  vim.keymap.set("n", "<C-0>", function()
    vim.g.neovide_scale_factor = 1.0
  end, { desc = "Reset zoom" })
end
