class CreatePlannedSets < ActiveRecord::Migration[8.1]
  def change
    create_table :planned_sets do |t|
      t.references :planned_workout, null: false, foreign_key: true
      t.references :exercise, null: false, foreign_key: true
      t.integer :sets, null: false
      t.integer :reps, null: false
      t.integer :weight_type, default: 0
      t.decimal :percentage, precision: 5, scale: 2
      t.decimal :rpe, precision: 3, scale: 1

      t.timestamps
    end
  end
end
