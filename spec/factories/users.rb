FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { 'password123' }
    password_confirmation { 'password123' }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    role { :member }

    trait :admin do
      role { :admin }
    end

    trait :manager do
      role { :manager }
    end

    trait :member do
      role { :member }
    end

    factory :admin_user, traits: [ :admin ]
    factory :manager_user, traits: [ :manager ]
    factory :member_user, traits: [ :member ]
  end
end
