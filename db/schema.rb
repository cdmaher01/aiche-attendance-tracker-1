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

ActiveRecord::Schema[8.0].define(version: 2026_10_09_061955) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "attendances", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.bigint "member_id", null: false
    t.datetime "time_of_check_in", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.bigint "role_at_check_in_id", null: false
    t.index ["event_id"], name: "index_attendances_on_event_id"
    t.index ["member_id", "event_id"], name: "index_attendances_on_member_id_and_event_id", unique: true
    t.index ["member_id"], name: "index_attendances_on_member_id"
    t.index ["role_at_check_in_id"], name: "index_attendances_on_role_at_check_in_id"
  end

  create_table "event_officers", primary_key: ["member_id", "event_id"], force: :cascade do |t|
    t.bigint "member_id", null: false
    t.bigint "event_id", null: false
    t.index ["event_id"], name: "index_event_officers_on_event_id"
    t.index ["member_id"], name: "index_event_officers_on_member_id"
  end

  create_table "event_types", force: :cascade do |t|
    t.string "event_type", limit: 255, null: false
    t.index ["event_type"], name: "index_event_types_on_event_type", unique: true
  end

  create_table "events", force: :cascade do |t|
    t.string "event_name", limit: 150, null: false
    t.string "event_location", limit: 255
    t.text "event_info"
    t.datetime "event_time", null: false
    t.datetime "created_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "updated_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.bigint "event_type_id", null: false
    t.index ["event_type_id"], name: "index_events_on_event_type_id"
  end

  create_table "members", force: :cascade do |t|
    t.string "first_name", limit: 100, null: false
    t.string "last_name", limit: 100, null: false
    t.string "email", limit: 255, null: false
    t.string "classification", limit: 50
    t.string "major", limit: 100
    t.bigint "role_id", null: false
    t.boolean "auto_created", default: false, null: false
    t.index ["email"], name: "index_members_on_email", unique: true
    t.index ["role_id"], name: "index_members_on_role_id"
  end

  create_table "roles", force: :cascade do |t|
    t.string "role_name", limit: 255, null: false
    t.index ["role_name"], name: "index_roles_on_role_name", unique: true
  end

  add_foreign_key "attendances", "events", on_delete: :cascade
  add_foreign_key "attendances", "members", on_delete: :cascade
  add_foreign_key "attendances", "roles", column: "role_at_check_in_id", on_delete: :restrict
  add_foreign_key "event_officers", "events", on_delete: :cascade
  add_foreign_key "event_officers", "members", on_delete: :cascade
  add_foreign_key "events", "event_types", on_delete: :restrict
  add_foreign_key "members", "roles", on_delete: :restrict
end
