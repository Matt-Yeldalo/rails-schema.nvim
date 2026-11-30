local parser = require("rails-schema.parser")
local renderer = require("rails-schema.renderer")
local schema_path = vim.fn.getcwd() .. "/tests/fixtures/app/db/schema.rb"

local function joined(lines) return table.concat(lines, "\n") end

describe("renderer", function()
  local schema = assert(parser.parse(schema_path, "users"))

  it("renders header and column constraints", function()
    local out = joined(renderer.render(schema, {}))
    assert.matches("Table: users", out, 1, true)
    assert.matches("5 columns", out, 1, true)
    assert.matches("NOT NULL", out, 1, true)
    assert.matches("default=0", out, 1, true)
    assert.matches("limit=100", out, 1, true)
  end)

  it("renders indexes and foreign keys when enabled", function()
    local out = joined(renderer.render(schema, { show_indexes = true, show_foreign_keys = true }))
    assert.matches("INDEXES", out, 1, true)
    assert.matches("email [unique]", out, 1, true)
    assert.matches("FOREIGN KEYS", out, 1, true)
    assert.matches("company_id → companies", out, 1, true)
  end)

  it("omits sections when disabled", function()
    local out = joined(renderer.render(schema, {}))
    assert.is_nil(out:find("INDEXES", 1, true))
    assert.is_nil(out:find("FOREIGN KEYS", 1, true))
  end)

  it("shows (none) for empty sections", function()
    local empty = { name = "t", columns = {}, indexes = {}, foreign_keys = {} }
    local out = joined(renderer.render(empty, { show_indexes = true, show_foreign_keys = true }))
    assert.matches("(none)", out, 1, true)
  end)
end)
