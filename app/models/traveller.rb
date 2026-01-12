# typed: false
# frozen_string_literal: true

class Traveller < ApplicationRecord
  belongs_to :quote

  validates :age, presence: true, numericality: {
                                    only_integer: true,
                                    greater_than_or_equal_to: 0,
                                    less_than_or_equal_to: 84,
                                    message: "must be between 0 and 84 years"
                                  }
  before_save :set_is_adult

  def adult?
    age >= 21
  end

  def child?
    age < 16
  end


  private

  def set_is_adult
    self.is_adult = adult?
  end
end
