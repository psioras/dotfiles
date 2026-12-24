return {
  "folke/snacks.nvim",
  opts = function(_, opts)
    opts.dashboard = opts.dashboard or {}
    opts.dashboard.preset = opts.dashboard.preset or {}
    opts.dashboard.preset.header = [[
╭──────────────────────────────╮
│ ● ● ●             zsh — prod │
├──────────────────────────────┤
│ $ git push --force           │
│ $ docker compose up -d       │
│ > deployed. on a friday.     │
│ $ █                          │
╰──────────────────────────────╯

   ~ it works on my machine ~   ]]
    -- Remote/local open buttons (config/open.lua) after "Recent Files", keeping LazyVim's default keys.
    local keys = opts.dashboard.preset.keys or {}
    local pos = #keys + 1
    for i, k in ipairs(keys) do
      if k.key == "r" then
        pos = i + 1
      end
    end
    table.insert(keys, pos, {
      icon = "󰣀 ",
      key = "R",
      desc = "Remote (ssh)",
      action = function() require("config.open").remote() end,
    })
    table.insert(keys, pos + 1, {
      icon = " ",
      key = "O",
      desc = "Open local (~)",
      action = function() require("config.open")["local"]() end,
    })
    opts.dashboard.preset.keys = keys
  end,
}
