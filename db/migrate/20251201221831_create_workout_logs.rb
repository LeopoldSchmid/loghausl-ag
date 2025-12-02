class CreateWorkoutLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :workout_logs do |t|
      t.references :user, null: false, foreign_key: true
      t.date :performed_on, null: false
      t.datetime :started_at
      t.datetime :finished_at
      t.text :notes
      t.integer :rating

      t.timestamps
    end
    
    add_index :workout_logs, [:user_id, :performed_on]
  end
end
