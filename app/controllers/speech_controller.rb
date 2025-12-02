class SpeechController < ApplicationController
  before_action :require_login

  def parse
    transcript = params[:transcript]
    workout_log_id = params[:workout_log_id]

    parser = Speech::Parser.new(transcript)
    result = parser.parse

    render json: result
  end

  def create_sets
    workout_log = current_user.workout_logs.find(params[:workout_log_id])
    data = params.permit!.to_h

    exercise = find_or_create_exercise(data[:exercise])
    
    sets_created = []
    data[:sets].each_with_index do |set_data, index|
      logged_set = workout_log.logged_sets.create!(
        exercise: exercise,
        set_number: workout_log.logged_sets.where(exercise: exercise).maximum(:set_number).to_i + index + 1,
        weight: set_data[:weight],
        reps: set_data[:reps]
      )
      sets_created << logged_set
    end

    render json: { 
      success: true, 
      sets_count: sets_created.count,
      redirect_url: workout_log_path(workout_log)
    }
  rescue ActiveRecord::RecordInvalid => e
    render json: { success: false, error: e.message }, status: :unprocessable_entity
  end

  private

  def find_or_create_exercise(exercise_data)
    if exercise_data[:id].present?
      Exercise.find(exercise_data[:id])
    else
      # Create user exercise if not found
      current_user.exercises.find_or_create_by!(
        name: exercise_data[:name],
        category: :compound,
        system_default: false
      )
    end
  end
end
