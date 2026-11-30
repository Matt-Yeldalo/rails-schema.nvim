local config = require("rails-schema.config")
local M = { buf = nil, win = nil }

local ns = vim.api.nvim_create_namespace("rails-schema")

local function define_highlights()
  for key, value in pairs(config.options.colors or {}) do
    local name = "RailsSchema" .. key:gsub("^%l", string.upper)
    if type(value) == "string" then
      vim.api.nvim_set_hl(0, name, { link = value })
    elseif type(value) == "table" then
      vim.api.nvim_set_hl(0, name, value)
    end
  end
end

local function highlight(buf, lines)
  local function mark(row, s, e, group)
    vim.api.nvim_buf_set_extmark(buf, ns, row, s, { end_col = e, hl_group = group })
  end
  local in_columns = false
  for i, line in ipairs(lines) do
    local row = i - 1
    if i == 1 then
      mark(row, 0, #line, "RailsSchemaTitle")
    elseif i == 2 then
      mark(row, 0, #line, "RailsSchemaSubtitle")
    elseif line:match("^NAME%s+TYPE") then
      mark(row, 0, #line, "RailsSchemaHeader")
    elseif line:match("^[A-Z ]+$") and line ~= "" then
      mark(row, 0, #line, "RailsSchemaHeading")
      in_columns = line == "COLUMNS"
    elseif line:match("^─+$") then
      mark(row, 0, #line, "RailsSchemaSeparator")
    elseif in_columns and line ~= "" then
      mark(row, 0, math.min(30, #line), "RailsSchemaConstraint")
      -- mark(row, 0, math.min(30, #line), "RailsSchemaName")
      -- if #line > 31 then mark(row, 31, math.min(45, #line), "RailsSchemaType") end
      -- if #line > 46 then mark(row, 46, #line, "RailsSchemaConstraint") end
    elseif line ~= "" then
      mark(row, 0, #line, "RailsSchemaConstraint")
    end
    if line == "" then in_columns = false end
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("RailsSchemaHighlights", { clear = true }),
  callback = define_highlights,
})

local function close()
  if M.win and vim.api.nvim_win_is_valid(M.win) then
    vim.api.nvim_win_close(M.win, true)
  end
  M.win, M.buf = nil, nil
end

function M.toggle(lines, source)
  if M.win and vim.api.nvim_win_is_valid(M.win) then
    close()
    return
  end

  local opts = config.options
  local width = math.max(40, math.floor(vim.o.columns * opts.width))
  local height = math.max(8, math.floor(vim.o.lines * opts.height))
  local row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1)
  local col = math.max(0, math.floor((vim.o.columns - width) / 2))

  M.buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(M.buf, 0, -1, false, lines)
  vim.bo[M.buf].buftype = "nofile"
  vim.bo[M.buf].bufhidden = "wipe"
  vim.bo[M.buf].swapfile = false
  vim.bo[M.buf].filetype = "rails-schema"
  define_highlights()
  highlight(M.buf, lines)

  M.win = vim.api.nvim_open_win(M.buf, true, {
    relative = "editor",
    width = width,
    height = math.min(height, #lines + 1),
    row = row,
    col = col,
    style = "minimal",
    border = opts.border,
    title = source and (" " .. vim.trim(opts.title) .. " · " .. source .. " ") or opts.title,
    title_pos = opts.title_pos,
  })

  vim.wo[M.win].wrap = false
  vim.wo[M.win].cursorline = true
  vim.keymap.set("n", "q", close, { buffer = M.buf, silent = true, desc = "Close schema window" })
  vim.keymap.set("n", "<Esc>", close, { buffer = M.buf, silent = true, desc = "Close schema window" })
end

return M
