class LoggedSet < ApplicationRecord
  belongs_to :workout_log
  belongs_to :exercise

  validates :set_number, presence: true
  validates :weight, presence: true, numericality: { greater_than: 0 }
  validates :reps, presence: true, numericality: { greater_than: 0 }
  validates :rpe, numericality: { greater_than_or_equal_to: 1, less_than_or_equal_to: 10 }, allow_nil: true

  before_save :calculate_estimated_1rm

  def volume
    weight * reps
  end

  private

  def calculate_estimated_1rm
    # Epley formula: 1RM = weight * (1 + reps/30)
    self.estimated_1rm = weight * (1 + reps / 30.0) if weight && reps
  end
end
