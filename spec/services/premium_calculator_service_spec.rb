require 'rails_helper'

RSpec.describe PremiumCalculatorService, type: :service do
  fixtures :trip_types, :excesses, :covers, :destinations, :ages, :durations, :premia

  let(:trip_type) { trip_types(:trip_type_return) }
    let(:start_date) { Date.today }
    let(:end_date) { Date.today + 14.days }
    let(:excess) { excesses(:excesses_one_hundred) }
    let(:cover) { covers(:covers_basic) }
    let(:destination) { destinations(:destinations_australia) }
    let(:age) { 40 }
    let(:quote) do
      create(:quote,
        trip_type: trip_type,
        cover: cover,
        excess: excess,
        start_date: start_date,
        end_date: end_date
      ).tap do |t|
        t.destinations.clear
        t.destinations << destination
        t.travellers.clear
        t.travellers << create(:traveller, quote: t, age: age)
      end
    end
    let(:service) { described_class.new(quote, cover) }
    let(:results) { service.call }

  describe '#call' do
    it 'returns a hash with all required keys' do
      expect(results).to have_key(:base_premium)
      expect(results).to have_key(:cruise_addon)
      expect(results).to have_key(:snow_addon)
      expect(results).to have_key(:total)
    end

    context 'calculates base premium' do
      it 'for single traveller' do
        base = premia(:premiums_base).multiplier
        age_multiplier = Age.find_multiplier_for_age(age)
        cover_multiplier = cover.multiplier
        destination_multiplier = destination.multiplier
        duration_multiplier = Duration.find_multiplier_for_days(14)
        excess_multiplier = excess.multiplier
        trip_multiplier = trip_type.multiplier

        expected_base_premium = base * excess_multiplier * age_multiplier * duration_multiplier *
                                destination_multiplier * trip_multiplier * cover_multiplier

        expect(results[:base_premium]).to be_within(0.01).of(expected_base_premium)
        expect(results[:cruise_addon]).to eq(0.0)
        expect(results[:snow_addon]).to eq(0.0)
        expect(results[:total]).to eq(results[:base_premium])
      end

      it 'for multiple travllers' do
        quote.travellers << create(:traveller, quote: quote, age: 50)

        expect(results[:base_premium]).to be > 0
        expect(results[:total]).to eq(results[:base_premium])
      end
    end

    context 'with cruise add-on' do
      let(:service) { described_class.new(quote, cover, include_cruise: true) }

      it 'adds cruise cost to total' do
        expected_cruise = destination.cruise_add_on_amount * quote.number_of_travellers

        expect(results[:cruise_addon]).to eq(expected_cruise)
        expect(results[:total]).to eq(results[:base_premium] + results[:cruise_addon])
      end

      it 'calculates cruise for multiple travellers' do
        quote.travellers << create(:traveller, quote: quote, age: 40)

        expected_cruise = destination.cruise_add_on_amount * 2
        expect(results[:cruise_addon]).to eq(expected_cruise)
      end
    end

    context 'with snow add-on' do
      before do
        quote.snow_start_date = quote.start_date + 1.day
        quote.snow_end_date = quote.start_date + 4.days
      end

      let(:service) { described_class.new(quote, cover, include_snow: true) }

      it 'calculates snow cost correctly' do
        ski_days = 3
        expected_snow = destination.ski_per_day_amount * ski_days * quote.travellers.count
        expect(results[:snow_addon]).to eq(expected_snow)
        expect(results[:total]).to eq(results[:base_premium] + results[:snow_addon])
      end

      it 'returns 0 when snow dates are missing' do
        quote.snow_start_date = nil
        quote.snow_end_date = nil

        expect(results[:snow_addon]).to eq(0.0)
      end
    end

    context 'with both cruise and snow add-ons' do
      before do
        quote.snow_start_date = quote.start_date + 1.day
        quote.snow_end_date = quote.start_date + 4.days
      end

      let(:service) { described_class.new(quote, cover, include_cruise: true, include_snow: true) }

      it 'includes both cruise and snow add-ons in total' do
        expect(results[:cruise_addon]).to be > 0
        expect(results[:snow_addon]).to be > 0
        expect(results[:total]).to eq(
          results[:base_premium] + results[:cruise_addon] + results[:snow_addon]
        )
      end
    end

    context 'with multiple destinations' do
      let(:fiji) { destinations(:destinations_fiji) }
      let(:indonesia) { destinations(:destinations_idn) }

      let(:quote_australia_only) do
        create(:quote,
          trip_type: trip_type,
          excess: excess,
          cover: cover,
          start_date: Date.today,
          end_date: Date.today + 7.days
        ).tap do |d|
          d.destinations.clear
          d.destinations << destinations(:destinations_australia)
          d.travellers.clear
          d.travellers << create(:traveller, quote: d, age: 30)
        end
      end

      before do
        quote.destinations.clear
        quote.destinations << destinations(:destinations_australia)
        quote.destinations << indonesia
      end

      it 'uses the highest zone destination for calculations' do
        service = described_class.new(quote_australia_only, cover)
        australia_result = service.call

        expect(results[:base_premium]).to be > australia_result[:base_premium]
      end
    end
  end
end
