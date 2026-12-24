return {
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>ag",
        function()
          local command = require("config.ai").command("codex")
          ---@type snacks.terminal.Opts
          local opts = {
            cwd = LazyVim.root(),
            win = {
              position = "right",
              width = 0.55,
              resize = false,
              enter = true,
              keys = {
                paste_clipboard = {
                  "<C-S-v>",
                  function()
                    local job = vim.b.terminal_job_id
                    if job then
                      vim.api.nvim_chan_send(job, vim.fn.getreg("+"))
                    end
                  end,
                  mode = "t",
                  desc = "Paste clipboard",
                },
                wider = {
                  "<M-l>",
                  function(self)
                    if self.win and vim.api.nvim_win_is_valid(self.win) then
                      local width = vim.api.nvim_win_get_width(self.win)
                      vim.api.nvim_win_set_width(self.win, width + 8)
                    end
                  end,
                  mode = { "n", "t" },
                  desc = "Widen Codex",
                },
                narrower = {
                  "<M-h>",
                  function(self)
                    if self.win and vim.api.nvim_win_is_valid(self.win) then
                      local width = vim.api.nvim_win_get_width(self.win)
                      vim.api.nvim_win_set_width(self.win, math.max(30, width - 8))
                    end
                  end,
                  mode = { "n", "t" },
                  desc = "Narrow Codex",
                },
              },
            },
          }

          Snacks.terminal.toggle(command, opts)
        end,
        desc = "AI: Toggle Codex",
      },
    },
  },
}
