class User < ApplicationRecord
  has_secure_password
  
  # Associations
  has_many :workout_logs, dependent: :destroy
  has_many :training_cycles, dependent: :destroy
  has_many :exercises, dependent: :destroy

  # Validations
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, if: -> { password.present? }
  validates :locale, inclusion: { in: %w[de en] }
  validates :unit_system, inclusion: { in: %w[metric imperial] }

  # Normalize email
  before_validation :normalize_email

  # Enums
  enum :locale, { de: "de", en: "en" }, prefix: true, validate: false
  enum :unit_system, { metric: "metric", imperial: "imperial" }, prefix: true, validate: false

  private

  def normalize_email
    self.email = email.to_s.downcase.strip
  end
end
