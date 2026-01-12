require 'rails_helper'

RSpec.describe Age, type: :model do
  describe 'find_multiplier_for_age' do
    it 'returns the correct multiplier for the age 25' do
      multplier = Age.find_multiplier_for_age(25)
      expect(multplier).to eq(1.0)
    end

    it 'returns the correct multiplier for the age 68' do
      multplier = Age.find_multiplier_for_age(68)
      expect(multplier).to eq(1.92)
    end

    it 'returns the correct multiplier for the minimum & maximum of age range 16-49' do
      multplier = Age.find_multiplier_for_age(16)
      expect(multplier).to eq(1.0)

      multplier = Age.find_multiplier_for_age(49)
      expect(multplier).to eq(1.0)
    end
  end
end
