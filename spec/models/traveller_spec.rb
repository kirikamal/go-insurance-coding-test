require 'rails_helper'

RSpec.describe Traveller, type: :model do
  describe 'validation' do
    it { should validate_presence_of(:age) }
  end

  describe '#adult?' do
    let(:traveller_1) { build(:traveller, age: 21) }
    let(:traveller_2) { build(:traveller, age: 15) }

    it 'returns true for age 21 and above' do
      expect(traveller_1.adult?).to be_truthy
    end

    it 'returns false for age below 16' do
      expect(traveller_2.adult?).to be_falsy
    end
  end

  describe '#child?' do
    let(:traveller_1) { build(:traveller, age: 14) }
    let(:traveller_2) { build(:traveller, age: 45) }

    it 'returns true for age below 16' do
      expect(traveller_1.child?).to be_truthy
    end

    it 'returns false for age 16 and above' do
      expect(traveller_2.child?).to be_falsy
    end
  end
end
