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

ActiveRecord::Schema[8.1].define(version: 2025_12_01_225308) do
  create_table "exercises", force: :cascade do |t|
    t.integer "category", null: false
    t.datetime "created_at", null: false
    t.json "equipment", default: []
    t.integer "movement_pattern"
    t.json "muscle_groups", default: []
    t.string "name", null: false
    t.string "name_en"
    t.boolean "system_default", default: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["category"], name: "index_exercises_on_category"
    t.index ["name", "user_id"], name: "index_exercises_on_name_and_user_id", unique: true
    t.index ["system_default"], name: "index_exercises_on_system_default"
    t.index ["user_id"], name: "index_exercises_on_user_id"
  end

  create_table "logged_sets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "estimated_1rm"
    t.integer "exercise_id", null: false
    t.text "notes"
    t.integer "reps", null: false
    t.decimal "rpe", precision: 3, scale: 1
    t.integer "set_number", null: false
    t.datetime "updated_at", null: false
    t.decimal "weight", precision: 6, scale: 2, null: false
    t.integer "workout_log_id", null: false
    t.index ["exercise_id", "created_at"], name: "index_logged_sets_on_exercise_id_and_created_at"
    t.index ["exercise_id"], name: "index_logged_sets_on_exercise_id"
    t.index ["workout_log_id", "set_number"], name: "index_logged_sets_on_workout_log_id_and_set_number"
    t.index ["workout_log_id"], name: "index_logged_sets_on_workout_log_id"
  end

  create_table "planned_sets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "exercise_id", null: false
    t.decimal "percentage", precision: 5, scale: 2
    t.integer "planned_workout_id", null: false
    t.integer "reps", null: false
    t.decimal "rpe", precision: 3, scale: 1
    t.integer "sets", null: false
    t.datetime "updated_at", null: false
    t.integer "weight_type", default: 0
    t.index ["exercise_id"], name: "index_planned_sets_on_exercise_id"
    t.index ["planned_workout_id"], name: "index_planned_sets_on_planned_workout_id"
  end

  create_table "planned_workouts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.integer "position"
    t.date "scheduled_date"
    t.integer "status", default: 0
    t.integer "training_cycle_id", null: false
    t.datetime "updated_at", null: false
    t.index ["training_cycle_id"], name: "index_planned_workouts_on_training_cycle_id"
  end

  create_table "program_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.json "logic", default: {}
    t.string "name", null: false
    t.boolean "system_default", default: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["user_id"], name: "index_program_templates_on_user_id"
  end

  create_table "training_cycles", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.date "end_date"
    t.string "name"
    t.integer "program_template_id", null: false
    t.date "start_date"
    t.json "training_maxes", default: {}
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["program_template_id"], name: "index_training_cycles_on_program_template_id"
    t.index ["user_id"], name: "index_training_cycles_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "locale", default: "de"
    t.string "name"
    t.string "password_digest", null: false
    t.json "preferences", default: {}
    t.string "unit_system", default: "metric"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  create_table "workout_logs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "finished_at"
    t.text "notes"
    t.date "performed_on", null: false
    t.integer "planned_workout_id"
    t.integer "rating"
    t.datetime "started_at"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["planned_workout_id"], name: "index_workout_logs_on_planned_workout_id"
    t.index ["user_id", "performed_on"], name: "index_workout_logs_on_user_id_and_performed_on"
    t.index ["user_id"], name: "index_workout_logs_on_user_id"
  end

  add_foreign_key "exercises", "users"
  add_foreign_key "logged_sets", "exercises"
  add_foreign_key "logged_sets", "workout_logs"
  add_foreign_key "planned_sets", "exercises"
  add_foreign_key "planned_sets", "planned_workouts"
  add_foreign_key "planned_workouts", "training_cycles"
  add_foreign_key "program_templates", "users"
  add_foreign_key "training_cycles", "program_templates"
  add_foreign_key "training_cycles", "users"
  add_foreign_key "workout_logs", "planned_workouts"
  add_foreign_key "workout_logs", "users"
end
