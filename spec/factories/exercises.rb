FactoryBot.define do
  factory :exercise do
    name { "MyString" }
    name_en { "MyString" }
    category { 1 }
    movement_pattern { 1 }
    muscle_groups { "" }
    equipment { "" }
    system_default { false }
    user { nil }
  end
end
