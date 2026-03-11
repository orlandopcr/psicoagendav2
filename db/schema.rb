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

ActiveRecord::Schema[7.1].define(version: 2024_01_01_000010) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "appointments", force: :cascade do |t|
    t.bigint "professional_id", null: false
    t.bigint "patient_id", null: false
    t.bigint "service_id", null: false
    t.bigint "organization_id", null: false
    t.datetime "start_at", null: false
    t.datetime "end_at", null: false
    t.integer "status", default: 0, null: false
    t.text "patient_notes"
    t.text "professional_notes"
    t.text "cancellation_reason"
    t.string "google_event_id"
    t.string "meeting_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_appointments_on_organization_id"
    t.index ["patient_id", "start_at"], name: "index_appointments_on_patient_id_and_start_at"
    t.index ["patient_id"], name: "index_appointments_on_patient_id"
    t.index ["professional_id", "start_at"], name: "index_appointments_on_professional_id_and_start_at"
    t.index ["professional_id"], name: "index_appointments_on_professional_id"
    t.index ["service_id"], name: "index_appointments_on_service_id"
    t.index ["start_at"], name: "index_appointments_on_start_at"
    t.index ["status"], name: "index_appointments_on_status"
  end

  create_table "availabilities", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "day_of_week", null: false
    t.time "start_time", null: false
    t.time "end_time", null: false
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "day_of_week"], name: "index_availabilities_on_user_id_and_day_of_week"
    t.index ["user_id"], name: "index_availabilities_on_user_id"
  end

  create_table "blocked_slots", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "start_at", null: false
    t.datetime "end_at", null: false
    t.string "reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_blocked_slots_on_user_id"
  end

  create_table "friendly_id_slugs", force: :cascade do |t|
    t.string "slug", null: false
    t.integer "sluggable_id", null: false
    t.string "sluggable_type", limit: 50
    t.string "scope"
    t.datetime "created_at"
    t.index ["slug", "sluggable_type", "scope"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope", unique: true
    t.index ["slug", "sluggable_type"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type"
    t.index ["sluggable_type", "sluggable_id"], name: "index_friendly_id_slugs_on_sluggable_type_and_sluggable_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "appointment_id"
    t.string "title", null: false
    t.text "body"
    t.string "notification_type"
    t.boolean "read", default: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["appointment_id"], name: "index_notifications_on_appointment_id"
    t.index ["user_id", "created_at"], name: "index_notifications_on_user_id_and_created_at"
    t.index ["user_id", "read"], name: "index_notifications_on_user_id_and_read"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug"
    t.text "description"
    t.string "phone"
    t.string "email"
    t.string "website"
    t.string "address"
    t.string "city"
    t.string "country", default: "Chile"
    t.string "primary_color", default: "#6366f1"
    t.string "secondary_color", default: "#8b5cf6"
    t.string "timezone", default: "America/Santiago"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "organization_type", default: 0, null: false
    t.index ["name"], name: "index_organizations_on_name", unique: true
    t.index ["organization_type"], name: "index_organizations_on_organization_type"
    t.index ["slug"], name: "index_organizations_on_slug", unique: true
  end

  create_table "services", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.text "description"
    t.integer "duration_minutes", default: 60, null: false
    t.decimal "price", precision: 10, scale: 2
    t.string "currency", default: "CLP"
    t.string "color", default: "#6366f1"
    t.boolean "active", default: true
    t.boolean "online", default: false
    t.string "meeting_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_services_on_organization_id"
    t.index ["user_id"], name: "index_services_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "phone"
    t.integer "role", default: 0, null: false
    t.boolean "active", default: true
    t.string "timezone", default: "America/Santiago"
    t.bigint "organization_id"
    t.string "google_uid"
    t.string "google_access_token"
    t.string "google_refresh_token"
    t.datetime "google_token_expires_at"
    t.boolean "google_calendar_sync", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "specialty"
    t.boolean "approved", default: false, null: false
    t.datetime "approved_at"
    t.index ["approved"], name: "index_users_on_approved"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["google_uid"], name: "index_users_on_google_uid"
    t.index ["organization_id"], name: "index_users_on_organization_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.index ["specialty"], name: "index_users_on_specialty"
  end

  add_foreign_key "appointments", "organizations"
  add_foreign_key "appointments", "services"
  add_foreign_key "appointments", "users", column: "patient_id"
  add_foreign_key "appointments", "users", column: "professional_id"
  add_foreign_key "availabilities", "users"
  add_foreign_key "blocked_slots", "users"
  add_foreign_key "notifications", "appointments"
  add_foreign_key "notifications", "users"
  add_foreign_key "services", "organizations"
  add_foreign_key "services", "users"
  add_foreign_key "users", "organizations"
end
