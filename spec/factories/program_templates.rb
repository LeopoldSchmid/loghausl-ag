FactoryBot.define do
  factory :program_template do
    name { "MyString" }
    description { "MyText" }
    system_default { false }
    logic { "" }
  end
end
