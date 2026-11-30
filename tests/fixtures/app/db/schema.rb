ActiveRecord::Schema[7.0].define(version: 2024_01_01_000000) do
  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "name", limit: 100
    t.integer "role", default: 0
    t.bigint "company_id"
    t.datetime "created_at", null: false
  end

  create_table "companies", force: :cascade do |t|
    t.string "title"
    t.index ["title"], name: "index_companies_on_title_block"
    t.index ["title", "id"], name: "index_companies_on_title_and_id", unique: true
  end

  add_index "users", ["email"], name: "index_users_on_email", unique: true
  add_index "users", ["company_id", "role"], name: "index_users_on_company_id_and_role"
  add_index "users", "name", name: "index_users_on_name"
  add_index "companies", ["title"], name: "index_companies_on_title"
  add_foreign_key "users", "companies", column: "company_id"
  add_foreign_key "companies", "users"
end
