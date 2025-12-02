FactoryBot.define do
  factory :workout_log do
    user { nil }
    performed_on { "2025-12-01" }
    started_at { "2025-12-01 23:18:31" }
    finished_at { "2025-12-01 23:18:31" }
    notes { "MyText" }
    rating { 1 }
  end
end
