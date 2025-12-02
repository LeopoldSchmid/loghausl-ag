FactoryBot.define do
  factory :planned_set do
    planned_workout { nil }
    exercise { nil }
    sets { 1 }
    reps { 1 }
    weight_type { 1 }
    percentage { "9.99" }
    rpe { "9.99" }
  end
end
