class CreateLoggedSets < ActiveRecord::Migration[8.1]
  def change
    create_table :logged_sets do |t|
      t.references :workout_log, null: false, foreign_key: true
      t.references :exercise, null: false, foreign_key: true
      t.integer :set_number, null: false
      t.decimal :weight, null: false, precision: 6, scale: 2
      t.integer :reps, null: false
      t.decimal :rpe, precision: 3, scale: 1
      t.text :notes

      t.timestamps
    end
    
    add_index :logged_sets, [:workout_log_id, :set_number]
    add_index :logged_sets, [:exercise_id, :created_at]
  end
end
