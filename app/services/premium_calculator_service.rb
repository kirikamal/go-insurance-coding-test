# typed: false
# frozen_string_literal: true

class PremiumCalculatorService < ApplicationService
  attr_reader :quote, :cover, :include_cruise, :include_snow

  def initialize(quote, cover_level, include_cruise: false, include_snow: false)
    @quote = quote
    @cover = cover_level
    @include_cruise = include_cruise
    @include_snow = include_snow
  end

  def call
    calculate_final_premium
  end

  private

  def calculate_final_premium
    travellers_premium = calculate_travellers_total_base_premium
    cruise_addon = calculate_cruise_addon
    snow_addon = calculate_snow_addon

    {
      base_premium: travellers_premium.round(2).to_f,
      cruise_addon: cruise_addon.round(2).to_f,
      snow_addon: snow_addon.round(2).to_f,
      total: (travellers_premium + cruise_addon + snow_addon).round(2).to_f
    }
  end

  def calculate_travellers_total_base_premium
    quote.travellers.sum { |traveller| calculate_traveller_base_premium(traveller) }
  end

  def calculate_traveller_base_premium(traveller)
    base = base_premium_multiplier
    age_multiplier = Age.find_multiplier_for_age(traveller.age)
    cover_multiplier = cover.multiplier
    destination_multiplier = highest_destination&.multiplier || 1.0
    duration_multiplier = Duration.find_multiplier_for_days(quote.number_of_trip_days)
    excess_multiplier = quote.excess.multiplier
    trip_multiplier = trip_type_multiplier

    # Formula: Base X Excess × Age × Duration × Destination × Trip Type × Level of Cover
    base * excess_multiplier * age_multiplier * duration_multiplier *
      destination_multiplier * trip_multiplier * cover_multiplier
  end

  def base_premium_multiplier
    Premium.find_by(premium_type: "base")&.multiplier || 1.0
  end

  def trip_type_multiplier
    quote.trip_type.multiplier
  end

  def highest_destination
    @highest_destination ||= quote.highest_destination
  end

  # Cruise addon cost = highest zone cruise amount * number of travellers
  def calculate_cruise_addon
    return 0.0 unless include_cruise
    return 0.0 unless highest_destination

    highest_destination.cruise_add_on_amount * quote.number_of_travellers
  end

  # Snow addon cost = ski days * highest zone ski amount * number of travellers
  def calculate_snow_addon
    return 0.0 unless include_snow
    return 0.0 if quote.snow_start_date.blank? || quote.snow_end_date.blank?
    return 0.0 unless highest_destination

    ski_days = (quote.snow_end_date - quote.snow_start_date).to_i
    highest_destination.ski_per_day_amount * ski_days * quote.number_of_travellers
  end
end
