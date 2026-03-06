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

ActiveRecord::Schema[7.0].define(version: 2025_11_25_185749) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "attack_logs", force: :cascade do |t|
    t.bigint "test_run_id", null: false
    t.jsonb "payload_used"
    t.integer "status_code"
    t.integer "duration_ms"
    t.string "error_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["test_run_id"], name: "index_attack_logs_on_test_run_id"
  end

  create_table "test_runs", force: :cascade do |t|
    t.bigint "test_session_id", null: false
    t.string "status_summary"
    t.string "chaos_level"
    t.integer "total_attacks"
    t.integer "failures_count"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["test_session_id"], name: "index_test_runs_on_test_session_id"
  end

  create_table "test_sessions", force: :cascade do |t|
    t.string "title"
    t.string "http_method"
    t.string "url"
    t.jsonb "headers"
    t.jsonb "params"
    t.jsonb "authorization"
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "attack_logs", "test_runs"
  add_foreign_key "test_runs", "test_sessions"
end
