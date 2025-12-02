class PlannedSet < ApplicationRecord
  belongs_to :planned_workout
  belongs_to :exercise

  enum :weight_type, { percentage: 0, absolute: 1, rpe: 2 }

  validates :sets, presence: true, numericality: { greater_than: 0 }
  validates :reps, presence: true, numericality: { greater_than: 0 }

  def display_weight(training_max = nil)
    case weight_type
    when "percentage"
      return "#{percentage}%" unless training_max
      weight = (training_max * (percentage / 100.0)).round(1)
      "#{weight} kg"
    when "absolute"
      "#{percentage} kg" # We use percentage field for absolute weight too
    when "rpe"
      "RPE #{rpe}"
    end
  end
end
