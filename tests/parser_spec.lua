local parser = require("rails-schema.parser")
local schema_path = vim.fn.getcwd() .. "/tests/fixtures/app/db/schema.rb"

describe("parser", function()
  it("parses columns with options", function()
    local schema = assert(parser.parse(schema_path, "users"))
    assert.equals(5, #schema.columns)
    assert.same({ name = "email", type = "string", null = "false" }, {
      name = schema.columns[1].name, type = schema.columns[1].type, null = schema.columns[1].null,
    })
    assert.equals("100", schema.columns[2].limit)
    assert.equals("0", schema.columns[3].default)
  end)

  it("only includes columns of the requested table", function()
    local schema = assert(parser.parse(schema_path, "companies"))
    assert.equals(1, #schema.columns)
    assert.equals("title", schema.columns[1].name)
  end)

  it("parses array and single-column indexes", function()
    local schema = assert(parser.parse(schema_path, "users"))
    assert.equals(3, #schema.indexes)
    assert.same({ "email" }, schema.indexes[1].columns)
    assert.is_true(schema.indexes[1].unique)
    assert.equals("index_users_on_email", schema.indexes[1].name)
    assert.same({ "company_id", "role" }, schema.indexes[2].columns)
    assert.is_false(schema.indexes[2].unique)
    assert.same({ "name" }, schema.indexes[3].columns)
  end)

  it("parses indexes declared inside the create_table block", function()
    local schema = assert(parser.parse(schema_path, "companies"))
    local names = {}
    for _, index in ipairs(schema.indexes) do names[index.name] = index end
    assert.same({ "title" }, names["index_companies_on_title_block"].columns)
    assert.same({ "title", "id" }, names["index_companies_on_title_and_id"].columns)
    assert.is_true(names["index_companies_on_title_and_id"].unique)
    assert.is_false(names["index_companies_on_title_block"].unique)
  end)

  it("does not treat t.index as a column", function()
    local schema = assert(parser.parse(schema_path, "companies"))
    assert.equals(1, #schema.columns)
  end)

  it("parses foreign keys for the requested table only", function()
    local schema = assert(parser.parse(schema_path, "users"))
    assert.equals(1, #schema.foreign_keys)
    assert.equals("companies", schema.foreign_keys[1].to_table)
    assert.equals("company_id", schema.foreign_keys[1].column)
  end)

  it("returns an error for a missing table", function()
    local schema, err = parser.parse(schema_path, "nope")
    assert.is_nil(schema)
    assert.matches("nope", err)
  end)
end)
