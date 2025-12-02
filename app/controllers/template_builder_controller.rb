class TemplateBuilderController < ApplicationController
  before_action :require_login

  def index
    @templates = current_user.program_templates.order(created_at: :desc)
    @system_templates = ProgramTemplate.where(system_default: true)
  end

  def new
    @template = current_user.program_templates.build(
      schema: default_schema
    )
  end

  def create
    @template = current_user.program_templates.build(template_params)
    
    if @template.save
      redirect_to template_builder_path(@template), notice: 'Template erstellt!'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @template = current_user.program_templates.find(params[:id])
  end

  def edit
    @template = current_user.program_templates.find(params[:id])
  end

  def update
    @template = current_user.program_templates.find(params[:id])
    
    if @template.update(template_params)
      redirect_to template_builder_path(@template), notice: 'Template aktualisiert!'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @template = current_user.program_templates.find(params[:id])
    @template.destroy
    redirect_to template_builder_index_path, notice: 'Template gelöscht!'
  end

  # AJAX endpoints for builder
  def add_week
    @template = current_user.program_templates.find(params[:id])
    week_number = params[:week_number].to_i
    
    schema = @template.schema
    schema['weeks'] ||= []
    schema['weeks'] << {
      'week' => week_number,
      'name' => "Woche #{week_number}",
      'days' => []
    }
    
    @template.update(schema: schema)
    render json: { success: true, week: schema['weeks'].last }
  end

  def add_day
    @template = current_user.program_templates.find(params[:id])
    week_index = params[:week_index].to_i
    day_number = params[:day_number].to_i
    
    schema = @template.schema
    schema['weeks'][week_index]['days'] << {
      'day' => day_number,
      'name' => "Tag #{day_number}",
      'exercises' => []
    }
    
    @template.update(schema: schema)
    render json: { success: true, day: schema['weeks'][week_index]['days'].last }
  end

  def add_exercise
    @template = current_user.program_templates.find(params[:id])
    week_index = params[:week_index].to_i
    day_index = params[:day_index].to_i
    exercise_id = params[:exercise_id].to_i
    
    exercise = Exercise.find(exercise_id)
    
    schema = @template.schema
    schema['weeks'][week_index]['days'][day_index]['exercises'] << {
      'exercise_id' => exercise_id,
      'exercise_name' => exercise.name,
      'type' => 'main',
      'sets' => []
    }
    
    @template.update(schema: schema)
    render json: { success: true, exercise: schema['weeks'][week_index]['days'][day_index]['exercises'].last }
  end

  def update_schema
    @template = current_user.program_templates.find(params[:id])
    
    if @template.update(schema: params[:schema])
      render json: { success: true }
    else
      render json: { success: false, errors: @template.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def template_params
    params.require(:program_template).permit(
      :name,
      :description,
      :duration_weeks,
      :public,
      schema: {}
    )
  end

  def default_schema
    {
      'name' => 'Neues Template',
      'version' => 1,
      'inputs' => {},
      'weeks' => [
        {
          'week' => 1,
          'name' => 'Woche 1',
          'days' => []
        }
      ]
    }
  end
end
