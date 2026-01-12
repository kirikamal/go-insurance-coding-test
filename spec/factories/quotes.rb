FactoryBot.define do
  factory :quote do
    trip_type { TripType.find_by(trip_type: "one_way") || TripType.create!(label: "One Way", trip_type: "one_way", multiplier: 1.0) }
    excess { Excess.find_by(value: 200) || Excess.create!(label: "$200", value: 200, multiplier: 1.0) }
    cover { Cover.find_by(cover_type: "basic") || Cover.create!(label: "Basic", cover_type: "basic", multiplier: 1.0) }
    start_date { Date.today + 7.days }
    end_date { Date.today + 14.days }
    cruise { false }
    snow { false }

    after(:build) do |quote|
      quote.travellers << build(:traveller, quote: quote) if quote.travellers.empty?
    end

    # Create at least one destination for valid quotes
    after(:build) do |quote|
      if quote.destinations.empty?
        dest = Destination.find_by(code: "AUS") || Destination.create!(
          label: "Australia",
          code: "AUS",
          zone: 1,
          multiplier: 1.4,
          ski_per_day_amount: 25,
          cruise_add_on_amount: 25
        )
        quote.destinations << dest
      end
    end

    trait :with_multiple_travellers do
      after(:build) do |quote|
        quote.travellers.clear
        quote.travellers << build(:traveller, quote: quote, age: 30)
        quote.travellers << build(:traveller, quote: quote, age: 35)
      end
    end

    trait :with_child_and_adult do
      after(:build) do |quote|
        quote.travellers.clear
        quote.travellers << build(:traveller, quote: quote, age: 25) # Adult
        quote.travellers << build(:traveller, quote: quote, age: 10) # Child
      end
    end

    trait :with_cruise do
      cruise { true }
    end

    trait :with_snow do
      snow { true }
      snow_start_date { Date.today + 7.days }
      snow_end_date { Date.today + 10.days }
    end

    trait :long_trip do
      start_date { Date.today + 30.days }
      end_date { Date.today + 60.days }
    end
  end
end
