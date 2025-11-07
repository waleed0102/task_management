FactoryBot.define do
  factory :task do
    title { Faker::Lorem.sentence(word_count: 3) }
    description { Faker::Lorem.paragraph }
    status { :pending }
    priority { :medium }
    due_date { 7.days.from_now }
    association :creator, factory: :user
    assignee { nil }
    completed_at { nil }

    trait :with_assignee do
      association :assignee, factory: :user
    end

    trait :pending do
      status { :pending }
    end

    trait :in_progress do
      status { :in_progress }
    end

    trait :completed do
      status { :completed }
      completed_at { 1.day.ago }
    end

    trait :archived do
      status { :archived }
    end

    trait :low_priority do
      priority { :low }
    end

    trait :high_priority do
      priority { :high }
    end

    trait :urgent do
      priority { :urgent }
    end

    trait :overdue do
      due_date { 5.days.ago }
      status { :pending }
    end

    trait :upcoming do
      due_date { 2.days.from_now }
    end
  end
end
