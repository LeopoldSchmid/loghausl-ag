FactoryBot.define do
  factory :training_cycle do
    user { nil }
    program_template { nil }
    name { "MyString" }
    start_date { "2025-12-01" }
    end_date { "2025-12-01" }
    active { false }
    training_maxes { "" }
  end
end
