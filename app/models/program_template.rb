class ProgramTemplate < ApplicationRecord
  belongs_to :user, optional: true
  has_many :training_cycles, dependent: :destroy

  validates :name, presence: true, uniqueness: { scope: :user_id }

  scope :system_defaults, -> { where(system_default: true) }
  scope :visible_to, ->(user) { where(system_default: true).or(where(user: user)) }

  # Logic structure:
  # {
  #   weeks: 4,
  #   days_per_week: 4,
  #   workouts: [
  #     {
  #       name: "Day 1 - Squat",
  #       exercises: [
  #         {
  #           name: "Squat",
  #           sets: [
  #             { sets: 1, reps: 5, percentage: 0.65 },
  #             { sets: 1, reps: 5, percentage: 0.75 },
  #             { sets: 1, reps: 5, percentage: 0.85 }
  #           ]
  #         }
  #       ]
  #     }
  #   ]
  # }
end
