FactoryBot.define do
  factory :key_result do
    objective
    sequence(:title) { |n| "Resultado-chave #{n}" }
    start_value { 0 }
    target_value { 100 }
    unit { "%" }
  end
end
