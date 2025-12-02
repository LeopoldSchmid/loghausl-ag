class PlannedWorkout < ApplicationRecord
  belongs_to :training_cycle
  has_many :planned_sets, dependent: :destroy
  has_many :exercises, through: :planned_sets

  enum :status, { pending: 0, skipped: 1, completed: 2 }

  scope :pending, -> { where(status: :pending) }
  scope :completed, -> { where(status: :completed) }
  scope :upcoming, -> { pending.order(:scheduled_date) }
  
  def next_up?
    self == training_cycle.planned_workouts.pending.order(:scheduled_date).first
  end
end
