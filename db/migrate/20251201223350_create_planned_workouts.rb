class CreatePlannedWorkouts < ActiveRecord::Migration[8.1]
  def change
    create_table :planned_workouts do |t|
      t.references :training_cycle, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.date :scheduled_date
      t.integer :position
      t.integer :status, default: 0

      t.timestamps
    end
  end
end
