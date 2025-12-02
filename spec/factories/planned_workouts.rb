FactoryBot.define do
  factory :planned_workout do
    training_cycle { nil }
    name { "MyString" }
    description { "MyText" }
    scheduled_date { "2025-12-01" }
    position { 1 }
    status { 1 }
  end
end
