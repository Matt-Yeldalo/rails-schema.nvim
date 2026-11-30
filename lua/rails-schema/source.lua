local db = require("rails-schema.db")
local detection = require("rails-schema.detection")
local parser = require("rails-schema.parser")

local M = {}

local function from_schema(root, model)
  local path = root .. "/db/schema.rb"
  if vim.fn.filereadable(path) == 0 then
    return nil, "db/schema.rb not found"
  end

  local last_err
  for _, candidate in ipairs(detection.table_candidates(root, model)) do
    local schema, err = parser.parse(path, candidate)
    if schema then return schema end
    last_err = err
  end
  return nil, last_err or ("No matching table for " .. model .. " in schema.rb")
end

-- Returns schema, source_name ("schema" or "db"), or nil, error.
function M.load(root, model, opts)
  local source = opts.source or "auto"

  if source == "db" then
    local schema, err = db.fetch(root, model, opts)
    return schema, "db", err
  end

  local schema, err = from_schema(root, model)
  if schema then return schema, "schema" end
  if source == "schema" then return nil, nil, err end

  local db_schema, db_err = db.fetch(root, model, opts)
  if db_schema then return db_schema, "db" end
  return nil, nil, string.format("%s; database fallback failed: %s", err, db_err)
end

return M
