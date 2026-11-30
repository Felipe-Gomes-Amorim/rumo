FactoryBot.define do
  factory :team do
    sequence(:name) { |n| "Time #{n}" }
  end
end
