FactoryBot.define do
  factory :objective do
    sequence(:title) { |n| "Objetivo #{n}" }
    description { "Por que este objetivo importa." }
    starts_on { Date.new(2027, 1, 1) }
    ends_on { Date.new(2027, 3, 31) }
    team
    # The owner belongs to the same team as the objective by default.
    owner { association :user, team: team }
  end
end
