# typed: false
# frozen_string_literal: true

class Age < ApplicationRecord
  def self.find_multiplier_for_age(age_value)
    where("age_minimum <= ? AND age_maximum >= ?", age_value, age_value)
      .first&.multiplier || 1.0
  end
end
