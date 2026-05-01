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

ActiveRecord::Schema[8.1].define(version: 2026_04_28_170706) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "ai_models", force: :cascade do |t|
    t.boolean "active"
    t.string "ai_provider"
    t.datetime "created_at", null: false
    t.string "model_default"
    t.jsonb "models_active"
    t.datetime "updated_at", null: false
  end

  create_table "ai_tests", force: :cascade do |t|
    t.string "ai_model"
    t.integer "completion_tokens"
    t.datetime "created_at", null: false
    t.integer "estimated_tokens"
    t.integer "max_tokens"
    t.text "prompt"
    t.integer "prompt_tokens"
    t.string "provider"
    t.jsonb "raw_response"
    t.integer "reasoning_tokens"
    t.string "response_format"
    t.text "response_text"
    t.integer "status"
    t.text "system_instructions"
    t.float "temperature"
    t.float "top_p"
    t.integer "total_tokens"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_ai_tests_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "api_access", default: false
    t.datetime "confirmation_sent_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "image"
    t.string "name"
    t.string "provider"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "uid"
    t.string "unconfirmed_email"
    t.datetime "updated_at", null: false
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "ai_tests", "users"
end
