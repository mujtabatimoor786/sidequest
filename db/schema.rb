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

ActiveRecord::Schema[8.1].define(version: 2026_12_07_200006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "activities", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.string "name", null: false
    t.text "description"
    t.integer "price_per_person"
    t.integer "duration_minutes"
    t.string "location"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_activities_on_event_id"
  end

  create_table "ai_chats", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_ai_chats_on_event_id", unique: true
  end

  create_table "ai_messages", force: :cascade do |t|
    t.bigint "ai_chat_id", null: false
    t.string "role", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ai_chat_id"], name: "index_ai_messages_on_ai_chat_id"
  end

  create_table "availabilities", force: :cascade do |t|
    t.bigint "participant_id", null: false
    t.date "available_on", null: false
    t.time "from_time"
    t.time "to_time"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["participant_id", "available_on"], name: "index_availabilities_on_participant_id_and_available_on", unique: true
    t.index ["participant_id"], name: "index_availabilities_on_participant_id"
  end

  create_table "events", force: :cascade do |t|
    t.bigint "group_id", null: false
    t.string "name", null: false
    t.text "description"
    t.integer "status", default: 0, null: false
    t.datetime "starts_at"
    t.string "location"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "activity_id"
    t.index ["activity_id"], name: "index_events_on_activity_id"
    t.index ["group_id"], name: "index_events_on_group_id"
  end

  create_table "group_chats", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_group_chats_on_event_id", unique: true
  end

  create_table "group_messages", force: :cascade do |t|
    t.bigint "group_chat_id", null: false
    t.bigint "participant_id", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_chat_id"], name: "index_group_messages_on_group_chat_id"
    t.index ["participant_id"], name: "index_group_messages_on_participant_id"
  end

  create_table "groups", force: :cascade do |t|
    t.string "name", null: false
    t.string "invite_token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invite_token"], name: "index_groups_on_invite_token", unique: true
  end

  create_table "members", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "group_id", null: false
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id"], name: "index_members_on_group_id"
    t.index ["user_id", "group_id"], name: "index_members_on_user_id_and_group_id", unique: true
    t.index ["user_id"], name: "index_members_on_user_id"
  end

  create_table "participants", force: :cascade do |t|
    t.bigint "member_id", null: false
    t.bigint "event_id", null: false
    t.text "preferences"
    t.integer "budget"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_participants_on_event_id"
    t.index ["member_id", "event_id"], name: "index_participants_on_member_id_and_event_id", unique: true
    t.index ["member_id"], name: "index_participants_on_member_id"
  end

  create_table "poll_options", force: :cascade do |t|
    t.bigint "poll_id", null: false
    t.bigint "activity_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["activity_id"], name: "index_poll_options_on_activity_id"
    t.index ["poll_id"], name: "index_poll_options_on_poll_id"
  end

  create_table "poll_votes", force: :cascade do |t|
    t.bigint "poll_id", null: false
    t.bigint "poll_option_id", null: false
    t.bigint "participant_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["participant_id"], name: "index_poll_votes_on_participant_id"
    t.index ["poll_id", "participant_id"], name: "index_poll_votes_on_poll_id_and_participant_id", unique: true
    t.index ["poll_id"], name: "index_poll_votes_on_poll_id"
    t.index ["poll_option_id"], name: "index_poll_votes_on_poll_option_id"
  end

  create_table "polls", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.datetime "closes_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_polls_on_event_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "activities", "events"
  add_foreign_key "ai_chats", "events"
  add_foreign_key "ai_messages", "ai_chats"
  add_foreign_key "availabilities", "participants"
  add_foreign_key "events", "activities"
  add_foreign_key "events", "groups"
  add_foreign_key "group_chats", "events"
  add_foreign_key "group_messages", "group_chats"
  add_foreign_key "group_messages", "participants"
  add_foreign_key "members", "groups"
  add_foreign_key "members", "users"
  add_foreign_key "participants", "events"
  add_foreign_key "participants", "members"
  add_foreign_key "poll_options", "activities"
  add_foreign_key "poll_options", "polls"
  add_foreign_key "poll_votes", "participants"
  add_foreign_key "poll_votes", "poll_options"
  add_foreign_key "poll_votes", "polls"
  add_foreign_key "polls", "events"
end
