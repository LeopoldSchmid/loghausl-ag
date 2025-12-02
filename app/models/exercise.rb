class Exercise < ApplicationRecord
  belongs_to :user, optional: true  # null for system exercises

  # Enums
  enum :category, {
    compound: 0,
    isolation: 1,
    cardio: 2
  }, prefix: true

  enum :movement_pattern, {
    push: 0,
    pull: 1,
    hinge: 2,
    squat: 3,
    lunge: 4,
    carry: 5,
    rotation: 6
  }, prefix: true, validate: false

  # Validations
  validates :name, presence: true
  validates :name, uniqueness: { scope: :user_id }
  validates :category, presence: true

  # Scopes
  scope :system_exercises, -> { where(system_default: true) }
  scope :user_exercises, ->(user) { where(user: user) }
  scope :available_for, ->(user) { where("user_id IS NULL OR user_id = ?", user&.id) }
  scope :by_category, ->(category) { where(category: category) }
  scope :by_movement, ->(pattern) { where(movement_pattern: pattern) }

  # Search
  scope :search, ->(query) {
    where("name LIKE ? OR name_en LIKE ?", "%#{query}%", "%#{query}%")
  }

  def display_name
    name
  end

  def muscle_groups_list
    muscle_groups.join(", ")
  end

  def equipment_list
    equipment.join(", ")
  end
end
