require 'rails_helper'

RSpec.describe Duration, type: :model do
  describe '.find_multiplier_for_days' do
    it 'returns the correct multiplier for days within range' do
      multiplier = Duration.find_multiplier_for_days(7)
      expect(multiplier).to eq(1.18)
    end

    it 'returns correct multiplier for short trips' do
      multiplier = Duration.find_multiplier_for_days(4)
      expect(multiplier).to eq(1.0)
    end
  end
end
