local function terminal_cmd()
  local command = require("config.ai").command("claude")
  return table.concat(vim.tbl_map(vim.fn.shellescape, command), " ")
end

return {
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    opts = function()
      return {
        terminal_cmd = terminal_cmd(),
        terminal = {
          provider = "snacks",
          split_side = "right",
          split_width_percentage = 0.55,
        },
      }
    end,
    keys = {
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "AI: Toggle Claude" },

      -- Ask about cursor line / visual selection: adds it as an @-mention in Claude's prompt.
      {
        "<leader>aa",
        function()
          local line = vim.fn.line(".")
          vim.cmd(("ClaudeCodeAdd %s %d %d"):format(vim.fn.fnameescape(vim.fn.expand("%:p")), line, line))
        end,
        desc = "AI: Ask Claude",
      },
      { "<leader>aa", "<cmd>ClaudeCodeSend<cr>", mode = "x", desc = "AI: Ask Claude" },
    },
  },
}
