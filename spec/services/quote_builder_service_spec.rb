require 'rails_helper'

RSpec.describe QuoteBuilderService, type: :service do
  describe '#call' do
    let(:quote) { create(:quote, start_date: Date.today, end_date: Date.today + 7.days) }
    let(:service) { described_class.new(quote) }
    let(:results) { service.call }

    context 'when build all quotes' do
      it 'returns pricing for all covers' do
        expect(results.size).to eq(3)
        expect(results.map { |m| m[:cover].label }).to contain_exactly("Basic", "Plus", "Elite")
      end

      it 'includes all pricing options for each cover' do
        results.each do |result|
          expect(result).to have_key(:cover)
          expect(result).to have_key(:base)
          expect(result).to have_key(:with_cruise)
          expect(result).to have_key(:with_snow)
          expect(result).to have_key(:with_both)
        end
      end

      it 'calculates different premiums for different covers' do
        basic_premium = results.find { |r| r[:cover].cover_type == 'basic' }
        elite_premium = results.find { |r| r[:cover].cover_type == 'elite' }

        expect(elite_premium[:base][:total]).to be > basic_premium[:base][:total]
      end
    end
  end
end
