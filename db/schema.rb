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

ActiveRecord::Schema[8.1].define(version: 2026_07_08_090000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "comments", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.bigint "submission_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["submission_id"], name: "index_comments_on_submission_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "leagues", force: :cascade do |t|
    t.integer "bonus_for_winner", default: 3
    t.datetime "created_at", null: false
    t.bigint "creator_id", null: false
    t.text "description"
    t.string "invite_code"
    t.string "name"
    t.integer "points_per_voter", default: 10
    t.boolean "public", default: false
    t.integer "rounds_count", default: 10
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_leagues_on_creator_id"
    t.index ["invite_code"], name: "index_leagues_on_invite_code", unique: true
  end

  create_table "memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "league_id", null: false
    t.integer "role", default: 0
    t.integer "total_points", default: 0
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["league_id"], name: "index_memberships_on_league_id"
    t.index ["user_id", "league_id"], name: "index_memberships_on_user_id_and_league_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "messages", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.bigint "messageable_id", null: false
    t.string "messageable_type", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["messageable_type", "messageable_id"], name: "index_messages_on_messageable"
    t.index ["user_id"], name: "index_messages_on_user_id"
  end

  create_table "rounds", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.bigint "league_id", null: false
    t.integer "round_number"
    t.integer "status"
    t.datetime "submission_deadline"
    t.string "theme"
    t.datetime "updated_at", null: false
    t.datetime "voting_deadline"
    t.string "youtube_playlist_id"
    t.string "youtube_playlist_url"
    t.index ["league_id"], name: "index_rounds_on_league_id"
  end

  create_table "submissions", force: :cascade do |t|
    t.string "artist_name"
    t.datetime "created_at", null: false
    t.integer "duration_seconds"
    t.integer "points_received", default: 0
    t.bigint "round_id", null: false
    t.string "song_title"
    t.text "submitter_comment"
    t.string "thumbnail_url"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.string "youtube_video_id"
    t.index ["round_id", "user_id"], name: "index_submissions_on_round_id_and_user_id", unique: true
    t.index ["round_id"], name: "index_submissions_on_round_id"
    t.index ["user_id"], name: "index_submissions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "avatar_url"
    t.datetime "created_at", null: false
    t.string "display_name"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.boolean "site_admin", default: false, null: false
    t.datetime "updated_at", null: false
    t.index "lower((display_name)::text)", name: "index_users_on_lower_display_name", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "votes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "points"
    t.bigint "submission_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["submission_id", "user_id"], name: "index_votes_on_submission_id_and_user_id", unique: true
    t.index ["submission_id"], name: "index_votes_on_submission_id"
    t.index ["user_id"], name: "index_votes_on_user_id"
  end

  create_table "voting_completions", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.bigint "round_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["round_id"], name: "index_voting_completions_on_round_id"
    t.index ["user_id", "round_id"], name: "index_voting_completions_on_user_id_and_round_id", unique: true
    t.index ["user_id"], name: "index_voting_completions_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "comments", "submissions"
  add_foreign_key "comments", "users"
  add_foreign_key "leagues", "users", column: "creator_id"
  add_foreign_key "memberships", "leagues"
  add_foreign_key "memberships", "users"
  add_foreign_key "messages", "users"
  add_foreign_key "rounds", "leagues"
  add_foreign_key "submissions", "rounds"
  add_foreign_key "submissions", "users"
  add_foreign_key "votes", "submissions"
  add_foreign_key "votes", "users"
  add_foreign_key "voting_completions", "rounds"
  add_foreign_key "voting_completions", "users"
end
