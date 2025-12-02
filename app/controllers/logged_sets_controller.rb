class LoggedSetsController < ApplicationController
  before_action :require_login

  def create
    @workout_log = current_user.workout_logs.find(params[:workout_log_id])
    @logged_set = @workout_log.logged_sets.build(logged_set_params)
    
    # Auto-increment set number
    @logged_set.set_number = @workout_log.logged_sets.where(exercise_id: @logged_set.exercise_id).maximum(:set_number).to_i + 1
    
    if @logged_set.save
      redirect_to workout_log_path(@workout_log, previous_set_id: @logged_set.id), notice: "Set gespeichert!"
    else
      redirect_to workout_log_path(@workout_log), alert: "Fehler: #{@logged_set.errors.full_messages.join(', ')}"
    end
  end

  def destroy
    @logged_set = LoggedSet.find(params[:id])
    @workout_log = @logged_set.workout_log
    
    if @workout_log.user_id == current_user.id
      @logged_set.destroy
      redirect_to workout_log_path(@workout_log), notice: "Set gelöscht"
    else
      redirect_to root_path, alert: "Nicht autorisiert"
    end
  end

  private

  def logged_set_params
    params.require(:logged_set).permit(:exercise_id, :weight, :reps, :rpe, :notes)
  end
end
