class TrainingCyclesController < ApplicationController
  before_action :require_login

  def index
    @active_cycle = current_user.training_cycles.active.first
    @past_cycles = current_user.training_cycles.where(active: false).order(end_date: :desc)
    @templates = ProgramTemplate.visible_to(current_user)
  end

  def new
    @template = ProgramTemplate.find(params[:template_id])
    @training_cycle = current_user.training_cycles.build(program_template: @template)
    
    # Initialize TMs with defaults or previous maxes
    @training_maxes = {
      "Squat" => 100,
      "Bench" => 80,
      "Deadlift" => 120,
      "OHP" => 50
    }
  end

  def create
    @template = ProgramTemplate.find(params[:program_template_id])
    @training_cycle = current_user.training_cycles.build(training_cycle_params)
    @training_cycle.program_template = @template
    @training_cycle.active = true
    
    if @training_cycle.save
      @training_cycle.generate_workouts!
      redirect_to training_cycle_path(@training_cycle), notice: "Programm erfolgreich gestartet! 🚀"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @training_cycle = current_user.training_cycles.find(params[:id])
    @upcoming_workouts = @training_cycle.planned_workouts.upcoming.limit(5)
  end

  private

  def training_cycle_params
    params.require(:training_cycle).permit(:name, :start_date, training_maxes: {})
  end
end
