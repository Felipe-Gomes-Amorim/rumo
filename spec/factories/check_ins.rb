FactoryBot.define do
  factory :check_in do
    key_result
    user
    value { 10 }
    comment { "Avançamos esta semana." }
    checked_on { Date.current }
  end
end
