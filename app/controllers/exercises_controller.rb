class ExercisesController < ApplicationController
  def index
    @exercises = Exercise.system_exercises
    
    # Filter by category if provided
    if params[:category].present?
      @exercises = @exercises.by_category(params[:category])
    end
    
    # Search if query provided
    if params[:query].present?
      @exercises = @exercises.search(params[:query])
    end
    
    @exercises = @exercises.order(:name)
  end

  def show
    @exercise = Exercise.find(params[:id])
  end

  def search
    query = params[:q].to_s.downcase
    exercises = Exercise.system_exercises
                       .where("LOWER(name) LIKE ?", "%#{query}%")
                       .limit(10)
                       .select(:id, :name, :category)

    render json: exercises.map { |e| 
      { 
        id: e.id, 
        name: e.name, 
        category: e.category 
      } 
    }
  end
end
