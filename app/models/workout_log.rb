class WorkoutLog < ApplicationRecord
  belongs_to :user
  belongs_to :planned_workout, optional: true
  has_many :logged_sets, dependent: :destroy
  has_many :exercises, through: :logged_sets

  validates :performed_on, presence: true
  validates :rating, inclusion: { in: 1..5 }, allow_nil: true

  scope :recent, -> { order(performed_on: :desc) }
  scope :for_user, ->(user) { where(user: user) }
  scope :on_date, ->(date) { where(performed_on: date) }

  def duration
    return nil unless started_at && finished_at
    ((finished_at - started_at) / 60).round # in minutes
  end

  def total_sets
    logged_sets.count
  end

  def total_volume
    logged_sets.sum { |set| set.weight * set.reps }
  end

  def exercises_list
    exercises.distinct.pluck(:name).join(", ")
  end
end
