-- "Jump anywhere" from one nvim, local or remote.
-- Used by the keymaps (config/keymaps.lua) and the dashboard buttons (plugins/dashboard.lua).
--   remote(): pick an ssh host, type a path, open scp://host/path in netrw
--   ["local"](): fuzzy-find any file or directory under ~
--                file -> opens it; directory -> becomes the cwd + explorer opens there
local M = {}

-- Hosts from ~/.ssh/config (wildcard patterns like `Host *` are skipped).
local function ssh_hosts()
  local hosts = {}
  local f = io.open(vim.fn.expand("~/.ssh/config"))
  if not f then
    return hosts
  end
  for line in f:lines() do
    local names = line:match("^%s*[Hh]ost%s+(.+)")
    for h in (names or ""):gmatch("%S+") do
      if not h:find("[*?!]") then
        table.insert(hosts, h)
      end
    end
  end
  f:close()
  return hosts
end

-- netrw runs ssh without a terminal, so ssh can't ask anything (unknown host key,
-- key passphrase) and just fails. Connect once without prompts first: that also opens
-- the shared connection netrw reuses. If ssh needs an answer, do it in a small
-- terminal instead; on success it closes and we continue, on failure it stays open
-- so the error is readable (any key closes it).
local function ensure_ssh(host, on_ok)
  vim.env.VSSH = "1" -- ssh connection sharing (Match exec in ~/.ssh/config)
  vim.notify("Connecting to " .. host .. "…")
  vim.system(
    { "ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=10", host, "true" },
    {},
    vim.schedule_wrap(function(res)
      if res.code == 0 then
        return on_ok()
      end
      local buf = vim.api.nvim_create_buf(false, true)
      local w, h = math.min(100, math.floor(vim.o.columns * 0.7)), 12
      local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = w,
        height = h,
        row = math.floor((vim.o.lines - h) / 2),
        col = math.floor((vim.o.columns - w) / 2),
        border = "rounded",
        title = " ssh " .. host .. " ",
        title_pos = "center",
      })
      vim.fn.jobstart({ "ssh", "-o", "ConnectTimeout=10", host, "true" }, {
        term = true,
        on_exit = vim.schedule_wrap(function(_, code)
          if code == 0 then
            if vim.api.nvim_win_is_valid(win) then
              vim.api.nvim_win_close(win, true)
            end
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
            on_ok()
          end
        end),
      })
      vim.cmd.startinsert()
    end)
  )
end

-- Same as the vssh zsh function. Path: empty = remote home; `app/` = ~/app/;
-- `/etc/nginx/` = absolute. End directories with / so netrw lists them.
function M.remote()
  vim.ui.select(ssh_hosts(), { prompt = "SSH host" }, function(host)
    if not host then
      return
    end
    ensure_ssh(host, function()
      vim.ui.input({ prompt = "Path on " .. host .. ": " }, function(path)
        if path == nil then
          return
        end
        vim.cmd.edit(vim.fn.fnameescape("scp://" .. host .. "/" .. path))
      end)
    end)
  end)
end

M["local"] = function()
  Snacks.picker.files({
    title = "Open (~)",
    cwd = vim.env.HOME,
    hidden = true,
    args = { "--type", "d" }, -- directories too, not just files
    -- big caches/tool dirs that would bury the useful results
    exclude = { "node_modules", ".cache", ".npm", ".gradle", ".vscode-server", ".local/lib", ".local/share", ".local/state" },
    confirm = function(picker, item)
      picker:close()
      if not item then
        return
      end
      local path = Snacks.picker.util.path(item)
      if vim.fn.isdirectory(path) == 1 then
        vim.cmd.cd(vim.fn.fnameescape(path)) -- find files / grep now search here
        if not Snacks.picker.get({ source = "explorer" })[1] then
          Snacks.explorer() -- an open explorer follows the cd by itself
        end
      else
        vim.cmd.edit(vim.fn.fnameescape(path))
      end
    end,
  })
end

return M
