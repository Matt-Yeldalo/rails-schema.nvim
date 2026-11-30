local M = {}

M.defaults = {
  border = "rounded",
  width = 0.55,
  height = 0.65,
  title = " Rails Schema ",
  title_pos = "center",
  show_indexes = true,
  show_foreign_keys = true,
  source = "auto", -- "auto" | "schema" | "db"
  rails_command = "bin/rails",
  environment = "development",
  -- Each group links to a theme group by default, so colours follow the current
  -- colourscheme. Override with a highlight table (e.g. { fg = "#ff0000", bold = true })
  -- or a string to link to another group.
  colors = {
    title = "Title",
    subtitle = "Comment",
    heading = "Statement",
    separator = "Comment",
    header = "Special",
    name = "Identifier",
    type = "Type",
    constraint = "Comment",
  },
}

M.options = vim.deepcopy(M.defaults)

function M.setup(opts)
  M.options = vim.tbl_deep_extend("force", vim.deepcopy(M.defaults), opts or {})
end

return M
