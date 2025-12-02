class TrainingCycle < ApplicationRecord
  belongs_to :user
  belongs_to :program_template
  has_many :planned_workouts, dependent: :destroy

  validates :name, presence: true
  validates :start_date, presence: true

  scope :active, -> { where(active: true) }

  def current_week
    return 1 unless start_date
    ((Date.today - start_date).to_i / 7) + 1
  end

  def progress
    total = planned_workouts.count
    return 0 if total == 0
    completed = planned_workouts.completed.count
    (completed.to_f / total * 100).round
  end

  def generate_workouts!
    return unless program_template.name.include?("5/3/1")

    # 5/3/1 Percentages
    weeks = {
      1 => { sets: [5, 5, 5], percentages: [0.65, 0.75, 0.85] },
      2 => { sets: [3, 3, 3], percentages: [0.70, 0.80, 0.90] },
      3 => { sets: [5, 3, 1], percentages: [0.75, 0.85, 0.95] },
      4 => { sets: [5, 5, 5], percentages: [0.40, 0.50, 0.60] } # Deload
    }

    schedule = program_template.logic["schedule"]
    
    (1..4).each do |week|
      schedule.each do |day_config|
        lift_name = day_config["lift"]
        exercise_id = day_config["exercise_id"]
        
        # Create Workout
        workout = planned_workouts.create!(
          name: "Week #{week} - #{lift_name}",
          description: "5/3/1 #{lift_name} Session",
          scheduled_date: start_date + ((week - 1) * 7).days + (day_config["day"] - 1).days,
          position: (week - 1) * 4 + day_config["day"]
        )

        # Main Lift Sets
        week_config = weeks[week]
        week_config[:sets].each_with_index do |reps, index|
          workout.planned_sets.create!(
            exercise_id: exercise_id,
            sets: 1,
            reps: reps,
            weight_type: :percentage,
            percentage: week_config[:percentages][index] * 100
          )
        end

        # BBB Sets (5x10 @ 50%)
        workout.planned_sets.create!(
          exercise_id: exercise_id,
          sets: 5,
          reps: 10,
          weight_type: :percentage,
          percentage: 50
        )
      end
    end
  end
end
