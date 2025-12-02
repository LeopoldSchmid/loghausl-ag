class WorkoutLogsController < ApplicationController
  before_action :require_login

  def index
    @workout_logs = current_user.workout_logs.recent.includes(:exercises)
  end

  def new
    if params[:planned_workout_id]
      @planned_workout = PlannedWorkout.find(params[:planned_workout_id])
      @workout_log = current_user.workout_logs.build(
        performed_on: Date.today,
        planned_workout: @planned_workout,
        notes: @planned_workout.description
      )
    else
      @workout_log = current_user.workout_logs.build(performed_on: Date.today)
    end
    @exercises = Exercise.system_exercises.order(:name)
  end

  def create
    @workout_log = current_user.workout_logs.build(workout_log_params)
    @workout_log.started_at = Time.current
    
    if @workout_log.save
      # If created from planned workout, copy sets
      if @workout_log.planned_workout
        copy_planned_sets(@workout_log)
      end
      
      redirect_to workout_log_path(@workout_log), notice: "Workout gestartet!"
    else
      @exercises = Exercise.system_exercises.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @workout_log = current_user.workout_logs.find(params[:id])
    @exercises = Exercise.system_exercises.order(:name)
    
    # Initialize new set for the form
    @new_set = LoggedSet.new(weight: 20)
    
    if params[:previous_set_id]
      previous_set = LoggedSet.find_by(id: params[:previous_set_id])
      if previous_set && previous_set.workout_log_id == @workout_log.id
        @new_set.exercise_id = previous_set.exercise_id
        @new_set.weight = previous_set.weight
        @new_set.reps = previous_set.reps
        @new_set.rpe = previous_set.rpe
      end
    end
  end

  def finish
    @workout_log = current_user.workout_logs.find(params[:id])
    @workout_log.update(finished_at: Time.current)
    
    # Update planned workout status if applicable
    if @workout_log.planned_workout
      @workout_log.planned_workout.completed!
    end
    
    redirect_to workout_logs_path, notice: "Workout abgeschlossen! 🎉"
  end

  private

  def workout_log_params
    params.require(:workout_log).permit(:performed_on, :notes, :planned_workout_id)
  end

  def copy_planned_sets(workout_log)
    planned_workout = workout_log.planned_workout
    training_cycle = planned_workout.training_cycle
    training_maxes = training_cycle.training_maxes

    planned_workout.planned_sets.order(:id).each_with_index do |planned_set, index|
      # Calculate weight
      weight = 0
      if planned_set.weight_type == "percentage"
        # Find TM for this exercise (simplified mapping for now)
        # In a real app, we'd map Exercise -> Lift Name explicitly
        lift_name = nil
        if planned_set.exercise.name.include?("Squat")
          lift_name = "Squat"
        elsif planned_set.exercise.name.include?("Bench")
          lift_name = "Bench"
        elsif planned_set.exercise.name.include?("Deadlift")
          lift_name = "Deadlift"
        elsif planned_set.exercise.name.include?("Overhead") || planned_set.exercise.name.include?("Press")
          lift_name = "OHP"
        end

        if lift_name && training_maxes[lift_name]
          tm = training_maxes[lift_name].to_f
          weight = (tm * (planned_set.percentage / 100.0)).round(1)
        end
      end

      workout_log.logged_sets.create!(
        exercise: planned_set.exercise,
        set_number: index + 1,
        weight: weight,
        reps: planned_set.reps,
        notes: "Target: #{planned_set.percentage.to_i}%"
      )
    end
  end
end
