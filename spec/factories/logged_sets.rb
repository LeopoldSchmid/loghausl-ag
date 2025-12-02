FactoryBot.define do
  factory :logged_set do
    workout_log { nil }
    exercise { nil }
    set_number { 1 }
    weight { "9.99" }
    reps { 1 }
    rpe { "9.99" }
    notes { "MyText" }
  end
end
