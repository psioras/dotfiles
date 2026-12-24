-- Completion menu: only <Tab> accepts. <CR> always inserts a newline, so a
-- preselected snippet or LSP item can never be expanded by accident.
--   <Tab>    accept the menu item; with no menu, accept the Copilot ghost text
--   <C-n>/<C-p>, <Up>/<Down>   move through the menu
--   <C-e>    close the menu (then <Tab> takes the Copilot ghost text)
return {
  {
    "saghen/blink.cmp",
    opts = {
      keymap = {
        preset = "super-tab",
      },
    },
  },
}
