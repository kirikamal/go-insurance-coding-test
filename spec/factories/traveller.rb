FactoryBot.define do
  factory :traveller do
    association :quote
    age { 30 }

    trait :adult do
      age { rand(21..60) }
    end

    trait :child do
      age { rand(5..15) }
    end
  end
end
