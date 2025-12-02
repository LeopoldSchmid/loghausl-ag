class StatsController < ApplicationController
  before_action :require_login

  def index
    @workout_count = current_user.workout_logs.count
    @total_volume = current_user.workout_logs.sum(&:total_volume)
    @total_duration = current_user.workout_logs.sum { |w| w.duration || 0 }

    # 1RM Progress for Main Lifts
    @progress_data = {}
    ["Squat", "Bench", "Deadlift", "Overhead Press"].each do |lift_name|
      # Find exercises matching the name
      exercise_ids = Exercise.where("name LIKE ? OR name_en LIKE ?", "%#{lift_name}%", "%#{lift_name}%").pluck(:id)
      
      # Get max E1RM per month
      sets = LoggedSet.joins(:workout_log)
        .where(workout_logs: { user_id: current_user.id })
        .where(exercise_id: exercise_ids)
        .includes(:workout_log) # Preload to avoid N+1 on performed_on access
      
      data = sets.group_by { |s| s.workout_log.performed_on.strftime("%b %Y") }
        .transform_values { |sets| sets.map(&:estimated_1rm).max }
      
      @progress_data[lift_name] = data if data.any?
    end
  end
end
