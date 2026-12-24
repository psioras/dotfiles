-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
-- LazyVim's animation and scrolling toggles only affect the current session.
vim.g.snacks_animate = false
vim.g.snacks_scroll = true
vim.opt.smoothscroll = true

vim.opt.termguicolors = true

-- Copilot as ghost text accepted with <Tab> only, not as items in the completion menu.
vim.g.ai_cmp = false

-- Floating windows and completion menus are 90% opaque.
vim.opt.winblend = 10
vim.opt.pumblend = 10

if vim.fn.has("wsl") == 1 then
  -- Share the Windows clipboard between separate Neovim processes in WSL.
  -- win32yank keeps UTF-8 (Greek, icons) intact, unlike clip.exe, and pastes faster than powershell.
  if vim.fn.executable("win32yank.exe") == 1 then
    local copy, paste = { "win32yank.exe", "-i", "--crlf" }, { "win32yank.exe", "-o", "--lf" }
    vim.g.clipboard = {
      name = "win32yank",
      copy = { ["+"] = copy, ["*"] = copy },
      paste = { ["+"] = paste, ["*"] = paste },
      cache_enabled = 0,
    }
  end
end
