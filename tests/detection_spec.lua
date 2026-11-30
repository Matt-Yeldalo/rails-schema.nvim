local detection = require("rails-schema.detection")
local root = vim.fn.getcwd() .. "/tests/fixtures/app"

describe("detection", function()
  it("finds the rails root from a nested file", function()
    assert.equals(root, detection.find_root(root .. "/app/models/admin/account.rb"))
  end)

  it("returns nil outside a rails project", function()
    assert.is_nil(detection.find_root("/tmp"))
  end)

  it("derives model paths, including namespaces", function()
    assert.equals("user", detection.model_name(root .. "/app/models/user.rb", root))
    assert.equals("admin/account", detection.model_name(root .. "/app/models/admin/account.rb", root))
  end)

  it("rejects files outside app/models", function()
    local name, err = detection.model_name(root .. "/db/schema.rb", root)
    assert.is_nil(name)
    assert.is_string(err)
  end)

  it("guesses table candidates, honouring explicit table_name", function()
    assert.equals("users", detection.table_candidates(root, "user")[1])
    assert.same({ "accounts", "admin_accounts", "account" }, detection.table_candidates(root, "admin/account"))
    assert.equals("legacy_people", detection.table_candidates(root, "legacy")[1])
    assert.equals("companies", detection.table_candidates(root, "company")[1])
  end)
end)
