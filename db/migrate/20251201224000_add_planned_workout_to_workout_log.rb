class AddPlannedWorkoutToWorkoutLog < ActiveRecord::Migration[8.1]
  def change
    add_reference :workout_logs, :planned_workout, null: true, foreign_key: true
  end
end
