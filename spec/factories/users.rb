FactoryBot.define do
  factory :user do
    name { "Ana Souza" }
    # A sequence gives each user a unique email, so the uniqueness rule never clashes.
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { "password123" }

    # Traits: create(:user, :admin), create(:user, :manager, team: team)...
    trait :admin do
      role { :admin }
    end

    trait :manager do
      role { :manager }
    end

    trait :member do
      role { :member }
    end
  end
end
