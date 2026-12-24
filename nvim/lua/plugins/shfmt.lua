-- Keep the space after shell redirects (`> "$file"`) when formatting on save.
--
-- shfmt ignores .editorconfig as soon as it gets any style flag. So pass flags
-- by default, but pass none when the project sets shfmt's own options there.
-- Plain indent settings are safe: Neovim already applies them to shiftwidth.
local shfmt_keys = {
  "space_redirects",
  "switch_case_indent",
  "binary_next_line",
  "function_next_line",
  "keep_padding",
  "shell_variant",
  "simplify",
  "minify",
  "ignore",
}

local function project_configures_shfmt(dirname)
  for _, file in ipairs(vim.fs.find(".editorconfig", { path = dirname, upward = true, limit = math.huge })) do
    for line in io.lines(file) do
      local key = line:match("^%s*([%w_]+)%s*=")
      if key and vim.tbl_contains(shfmt_keys, key:lower()) then
        return true
      end
    end
  end
  return false
end

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        shfmt = {
          args = function(_, ctx)
            local args = { "-filename", "$FILENAME" }
            if not project_configures_shfmt(ctx.dirname) then
              local indent = vim.bo[ctx.buf].expandtab and ctx.shiftwidth or 0
              vim.list_extend(args, { "-i", tostring(indent), "-sr" })
            end
            return args
          end,
        },
      },
    },
  },
}
