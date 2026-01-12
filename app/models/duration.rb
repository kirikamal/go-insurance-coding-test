# typed: false
# frozen_string_literal: true

class Duration < ApplicationRecord
  def self.find_multiplier_for_days(days)
    where("minimum_days <= ? AND maximum_days >= ?", days, days)
      .first&.multiplier || 1.0
  end
end
