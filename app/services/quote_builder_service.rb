# typed: false
# frozen_string_literal: true

class QuoteBuilderService < ApplicationService
  attr_reader :quote

  def initialize(quote)
    @quote = quote
  end

  def call
    build_all_quotes
  end


  private

  def build_all_quotes
    Cover.all.map do |cover|
      {
        cover: cover,
        base: calculate_base(cover),
        with_cruise: calculate_with_cruise(cover),
        with_snow: calculate_with_snow(cover),
        with_both: calculate_both(cover)
      }
    end
  end

  # def build_for_cover(cover, include_cruise: false, include_snow: false)
  #   PremiumCalculatorService.call(
  #     quote,
  #     cover,
  #     include_cruise: include_cruise,
  #     include_snow: include_snow
  #   )
  # end

  def calculate_base(cover)
    PremiumCalculatorService.call(quote, cover, include_cruise: false, include_snow: false)
  end

  def calculate_with_cruise(cover)
    PremiumCalculatorService.call(quote, cover, include_cruise: true, include_snow: false)
  end

  def calculate_with_snow(cover)
    PremiumCalculatorService.call(quote, cover, include_cruise: false, include_snow: true)
  end

  def calculate_both(cover)
    PremiumCalculatorService.call(quote, cover, include_cruise: true, include_snow: true)
  end
end
