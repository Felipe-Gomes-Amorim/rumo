FactoryBot.define do
  factory :user do
    name { "Ana Souza" }
    # A sequence gives each user a unique email, so the uniqueness rule never clashes.
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { "password123" }
  end
end
