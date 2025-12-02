class PagesController < ApplicationController
  def home
    if logged_in?
      # Stats for homepage
      @workout_count = current_user.workout_logs.count
      
      # Get max Squat E1RM
      squat_id = Exercise.where("name LIKE ?", "%Squat%").pluck(:id)
      @max_squat = current_user.workout_logs
        .joins(:logged_sets)
        .where(logged_sets: { exercise_id: squat_id })
        .maximum("logged_sets.estimated_1rm") || 0
        
      # Completion rate (simplified)
      total_planned = current_user.training_cycles.active.first&.planned_workouts&.count || 0
      completed = current_user.training_cycles.active.first&.planned_workouts&.completed&.count || 0
      @completion_rate = total_planned > 0 ? (completed.to_f / total_planned * 100).round : 0
      
      # Active Cycle
      @active_cycle = current_user.training_cycles.active.first
    end
  end
end
