-- netrw + vim-vinegar, mainly for editing files on remote VMs (nvim scp://host/).
--   -        open the file's directory (or go up a directory inside netrw)
--   p        preview the file under the cursor in a vertical split
--   gh       toggle dotfiles
--   I        toggle the netrw banner
return {
  {
    "tpope/vim-vinegar",
    lazy = false,
    init = function()
      vim.g.netrw_banner = 0 -- vinegar sets this too; keep it explicit
      vim.g.netrw_preview = 1 -- `p` previews in a vertical split instead of horizontal
      vim.g.netrw_alto = 0 -- preview opens on the right of the listing
      vim.g.netrw_winsize = 30 -- listing keeps 30% of the width, preview gets the rest
      vim.g.netrw_liststyle = 0 -- one file per line (press `i` to cycle styles)
      -- Line numbers (absolute + relative) in listings, so `12j<CR>` jumps straight to an entry.
      vim.g.netrw_bufsettings = "noma nomod nu rnu nobl nowrap ro"
    end,
  },
  -- Local directories (`nvim .`) still open in the snacks explorer; netrw only
  -- handles scp:// URLs, which snacks never takes over.
}
