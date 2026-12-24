local function command()
  return require("config.ai").command("opencode", "--port")
end

---@return snacks.terminal.Opts
local function terminal_opts()
  return {
    cwd = LazyVim.root(),

    win = {
      position = "right",

      -- Start reasonably large and preserve manual resizing.
      width = 0.55,
      resize = false,

      enter = false,

      keys = {
        wider = {
          "<M-l>",
          function(self)
            if self.win and vim.api.nvim_win_is_valid(self.win) then
              local width = vim.api.nvim_win_get_width(self.win)
              vim.api.nvim_win_set_width(self.win, width + 8)
            end
          end,
          mode = { "n", "t" },
          desc = "Widen OpenCode",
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
          desc = "Narrow OpenCode",
        },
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
      },
    },
  }
end

---@param create? boolean
---@return snacks.win?, boolean?
local function get_terminal(create)
  local opts = terminal_opts()
  opts.create = create
  return Snacks.terminal.get(command(), opts)
end

return {
  {
    "nickjvandyke/opencode.nvim",
    version = "*",
    dependencies = { "folke/snacks.nvim" },

    config = function()
      vim.g.opencode_opts = {
        server = {
          start = function()
            local terminal, created = get_terminal(true)
            if terminal and not created then
              terminal:show()
            end
          end,
        },
      }

      -- Open OpenCode's action/prompt selector.
      vim.keymap.set({ "n", "x" }, "<leader>as", function()
        require("opencode").select()
      end, { desc = "AI: OpenCode Actions" })

      -- THIS is the actual show/hide toggle.
      vim.keymap.set("n", "<leader>ao", function()
        Snacks.terminal.toggle(command(), terminal_opts())
      end, { desc = "AI: Toggle OpenCode" })

      -- If you submit a prompt while the panel is hidden,
      -- automatically show OpenCode so you can see the reply.
      vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("opencode_terminal", { clear = true }),
        pattern = "OpencodeEvent:tui.command.execute",
        callback = function(args)
          local event = args.data and args.data.event

          if event and event.properties and event.properties.command == "prompt.submit" then
            local terminal = get_terminal(false)
            if terminal then
              terminal:show()
            end
          end
        end,
      })
    end,
  },
}
