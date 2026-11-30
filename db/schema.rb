# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_11_30_205521) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "check_ins", force: :cascade do |t|
    t.bigint "key_result_id", null: false
    t.bigint "user_id", null: false
    t.decimal "value", precision: 12, scale: 2, null: false
    t.text "comment"
    t.date "checked_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key_result_id", "checked_on"], name: "index_check_ins_on_key_result_id_and_checked_on"
    t.index ["user_id"], name: "index_check_ins_on_user_id"
  end

  create_table "key_results", force: :cascade do |t|
    t.bigint "objective_id", null: false
    t.string "title", null: false
    t.decimal "start_value", precision: 12, scale: 2, null: false
    t.decimal "target_value", precision: 12, scale: 2, null: false
    t.decimal "current_value", precision: 12, scale: 2, null: false
    t.string "unit"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["objective_id"], name: "index_key_results_on_objective_id"
    t.check_constraint "target_value <> start_value", name: "key_results_target_differs_from_start"
  end

  create_table "objectives", force: :cascade do |t|
    t.string "title", null: false
    t.text "description"
    t.date "starts_on", null: false
    t.date "ends_on", null: false
    t.string "status", default: "draft", null: false
    t.bigint "owner_id", null: false
    t.bigint "team_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id"], name: "index_objectives_on_owner_id"
    t.index ["team_id"], name: "index_objectives_on_team_id"
    t.check_constraint "ends_on >= starts_on", name: "objectives_period_order"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_teams_on_lower_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "role", default: "member", null: false
    t.bigint "team_id"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["team_id"], name: "index_users_on_team_id"
  end

  add_foreign_key "check_ins", "key_results"
  add_foreign_key "check_ins", "users"
  add_foreign_key "key_results", "objectives"
  add_foreign_key "objectives", "teams"
  add_foreign_key "objectives", "users", column: "owner_id"
  add_foreign_key "sessions", "users"
  add_foreign_key "users", "teams"
end
