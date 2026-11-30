local M = {}

local function clean(value)
  if value == nil or value == vim.NIL then return nil end
  return value
end

local function text(value)
  value = clean(value)
  return value ~= nil and tostring(value) or nil
end

-- Asks Rails for the table and its structure in a single runner call, so model
-- table overrides, multiple databases and structure.sql all work.
local function script(model_path)
  return string.format(
    [[model = %q.camelize.safe_constantize
abort("Model not found") unless model
table = model.table_name
conn = model.respond_to?(:lease_connection) ? model.lease_connection : model.connection
puts({
  table: table,
  columns: model.columns.map { |c| { name: c.name, type: c.type.to_s, null: c.null, default: c.default, limit: c.limit, precision: c.precision, scale: c.scale } },
  indexes: conn.indexes(table).map { |i| { name: i.name, columns: Array(i.columns), unique: i.unique } },
  foreign_keys: conn.foreign_keys(table).map { |f| { to_table: f.to_table, column: f.column, primary_key: f.primary_key, name: f.name } },
}.to_json)]],
    model_path
  )
end

function M.decode(output)
  local json
  for line in output:gmatch("[^\r\n]+") do
    if line:match("^{") then json = line end
  end
  if not json then return nil, "Rails returned no schema data" end

  local ok, data = pcall(vim.json.decode, json)
  if not ok or type(data) ~= "table" then return nil, "Could not decode Rails output" end

  local schema = { name = data.table, columns = {}, indexes = {}, foreign_keys = {} }
  for _, c in ipairs(data.columns or {}) do
    table.insert(schema.columns, {
      name = c.name,
      type = c.type,
      null = clean(c.null) == false and "false" or nil,
      default = text(c.default),
      limit = text(c.limit),
      precision = text(c.precision),
      scale = text(c.scale),
    })
  end
  for _, i in ipairs(data.indexes or {}) do
    table.insert(schema.indexes, { name = clean(i.name), columns = i.columns or {}, unique = i.unique == true })
  end
  for _, f in ipairs(data.foreign_keys or {}) do
    table.insert(schema.foreign_keys, {
      to_table = f.to_table,
      column = clean(f.column),
      primary_key = clean(f.primary_key),
      name = clean(f.name),
    })
  end
  return schema
end

function M.fetch(root, model_path, opts)
  opts = opts or {}
  local args = { opts.rails_command or "bin/rails", "runner", "-e", opts.environment or "development", script(model_path) }
  local escaped = {}
  for _, arg in ipairs(args) do
    table.insert(escaped, vim.fn.shellescape(arg))
  end
  local output = vim.fn.system("cd " .. vim.fn.shellescape(root) .. " && " .. table.concat(escaped, " "))

  if vim.v.shell_error ~= 0 then
    return nil, vim.trim(output)
  end
  return M.decode(output)
end

return M
