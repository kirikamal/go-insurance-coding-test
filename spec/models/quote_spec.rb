require 'rails_helper'

RSpec.describe Quote, type: :model do
  fixtures :destinations

  describe 'validations' do
    it { should validate_presence_of(:trip_type) }
    it { should validate_presence_of(:cover) }
    it { should validate_presence_of(:start_date) }
    it { should validate_presence_of(:end_date) }
    it { should validate_presence_of(:excess) }
  end

  describe 'date validations' do
    it 'is valid with end_date greater than start_date' do
      quote = build(:quote, start_date: Date.today, end_date: Date.today + 7.days)
      expect(quote).to be_valid
    end

    it 'returns error message when end_date is less than or equal to start_date' do
      quote = build(:quote, start_date: Date.today, end_date: Date.today)
      expect(quote).not_to be_valid
      expect(quote.errors[:end_date]).to include("must be greater than start_date")
    end

    it 'returns error message when the trip duration is over 2 years (730 days)' do
      quote = build(:quote, start_date: Date.today, end_date: Date.today + 735.days)
      expect(quote).not_to be_valid
      expect(quote.errors[:end_date]).to include("trip cannot be exceeded 2 years (730 days)")
    end

    it 'is valid with trip duration exactly 2 years (730 days)' do
      quote = build(:quote, start_date: Date.today, end_date: Date.today + 730.days)
      expect(quote).to be_valid
    end

    it 'is invalid when advance booking is more than 18 months' do
      quote = build(:quote, start_date: 19.months.from_now.to_date, end_date: 19.months.from_now.to_date + 5.days)
      expect(quote).not_to be_valid
      expect(quote.errors[:start_date]).to include("cannot book more than 18 months in advance")
    end

    it 'is valid when advance booking is exactly 18 months' do
      quote = build(:quote, start_date: 18.months.from_now.to_date, end_date: 18.months.from_now.to_date + 5.days)
      expect(quote).to be_valid
    end
  end

  describe '#snow_dates_within_trip_dates' do
    let(:snow_start_date) { Date.today + 2.days }
    let(:snow_end_date) { Date.today + 5.days }

    context 'when snow dates within trip dates' do
      let(:quote) { build(:quote, start_date: Date.today, end_date: Date.today + 10.days, snow: true, snow_start_date: snow_start_date, snow_end_date: snow_end_date) }

      it 'is valid' do
        expect(quote).to be_valid
      end
    end

    context 'when snow dates are not within trip dates' do
      let(:snow_start_date) { Date.today - 2.days }
      let(:quote) { build(:quote, start_date: Date.today, end_date: Date.today + 10.days, snow: true, snow_start_date: snow_start_date, snow_end_date: snow_end_date) }

      context 'when snow_start_date is before trip start_date' do
        it 'is not valid' do
          expect(quote).not_to be_valid
          expect(quote.errors[:snow_start_date]).to include("must be within trip dates")
        end
      end

      context 'when snow_end_date is after trip end_date' do
        let(:snow_end_date) { Date.today + 15.days }

        it 'is not valid' do
          expect(quote).not_to be_valid
          expect(quote.errors[:snow_end_date]).to include("must be within trip dates")
        end
      end

      context 'when snow_end_date is before or equal to snow_start_date' do
        let(:snow_start_date) { Date.today + 2.days }
        let(:snow_end_date) { Date.today + 1.days }

        it 'is not valid' do
          expect(quote).not_to be_valid
          expect(quote.errors[:snow_end_date]).to include("must be after snow start date")
        end
      end
    end
  end

  describe '#at_least_one_destination' do
    it 'is invalid without at least one destination' do
      quote = build(:quote)
      quote.destinations.clear

      expect(quote).not_to be_valid
      expect(quote.errors[:base]).to include("must select at least one destination")
    end
  end

  describe '#at_least_one_traveller' do
    it 'is invalid without at least one traveller' do
      quote = build(:quote)
      quote.travellers.clear

      expect(quote).not_to be_valid
      expect(quote.errors[:base]).to include("must have at least one travller")
    end
  end

  describe '#children_must_have_adult' do
    it 'is invalid when child travels without an adult' do
      quote = build(:quote)
      quote.travellers.clear
      quote.travellers << build(:traveller, quote: quote, age: 14)

      expect(quote).not_to be_valid
      expect(quote.errors[:base]).to include("Children under 16 must be travelling with an adult")
    end

    it 'is valid when child travels with an adult' do
      quote = build(:quote, :with_child_and_adult)
      expect(quote).to be_valid
    end
  end

  describe '#travellers_under_max_age' do
    it 'is invalid when any traveller is over 84 years old' do
      quote = build(:quote)
      quote.travellers.clear
      quote.travellers << build(:traveller, quote: quote, age: 90)

      expect(quote).not_to be_valid
      expect(quote.errors[:base]).to include("Maximum age for travellers is 84 years")
    end
  end

  describe '#number_of_trip_days' do
    let(:start_date) { Date.today }
    let(:end_date) { Date.today+ 7.days }
    let(:quote) { build(:quote, start_date: start_date, end_date: end_date) }

    context 'when start & end dates are valid' do
      it 'returns the number of trip days' do
        expect(quote.number_of_trip_days).to eq(7)
      end
    end

    context 'when start or end date is blank' do
      let(:start_date) { nil }
      let(:end_date) { nil }

      it 'returns 0' do
        expect(quote.number_of_trip_days).to eq(0)
      end
    end
  end

  describe '#highest_destination' do
    it 'returns the destination with the highest zone' do
      quote = create(:quote)
      australia = destinations(:destinations_australia) # zone 1
      indonesia = destinations(:destinations_idn) # zone 4

      quote.destinations.clear
      quote.destinations << australia
      quote.destinations << indonesia

      expect(quote.highest_destination).to eq(indonesia)
    end
  end
end
