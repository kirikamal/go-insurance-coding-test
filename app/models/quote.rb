# typed: false
# frozen_string_literal: true

class Quote < ApplicationRecord
  belongs_to :trip_type, class_name: 'TripType', optional: false

  has_many :quotes_to_destinations, class_name: 'QuotesToDestination'
  has_many :destinations, through: :quotes_to_destinations, source: :destination, join_table: :quotes_to_destinations, class_name: 'Destination'

  belongs_to :excess, class_name: 'Excess', optional: false
  belongs_to :cover, class_name: 'Cover', optional: true

  has_many :travellers, dependent: :destroy
  accepts_nested_attributes_for :travellers, allow_destroy: true, reject_if: :all_blank

  validates :trip_type, presence: true
  validates :cover, presence: true
  validates :start_date, :end_date, presence: true
  validates :excess, presence: true

  validate :check_end_date_greater_than_start_date
  validate :trip_within_maximum_duration
  validate :advance_booking_window
  validate :snow_dates_within_trip_dates
  validate :at_least_one_destination
  validate :at_least_one_traveller
  validate :children_must_have_adult
  validate :travellers_under_max_age

  def number_of_trip_days
    return 0 if start_date.blank? || end_date.blank?
    (end_date - start_date).to_i
  end

  def highest_destination
    destinations.order(zone: :desc).first
  end

  def number_of_travellers
    return 0 if travellers.empty?
    travellers.count
  end


  private

  def check_end_date_greater_than_start_date
    return if end_date.blank? || start_date.blank?

    if end_date <= start_date
      errors.add(:end_date, "must be greater than start_date")
    end
  end

  def trip_within_maximum_duration
    return if end_date.blank? || start_date.blank?

    number_of_days = (end_date - start_date).to_i

    if number_of_days > 730
      errors.add(:end_date, "trip cannot be exceeded 2 years (730 days)")
    end
  end

  def advance_booking_window
    return if start_date.blank?

    max_advance = 18.months.from_now.to_date
    if start_date > max_advance
      errors.add(:start_date, "cannot book more than 18 months in advance")
    end
  end

  def snow_dates_within_trip_dates
    return if snow_start_date.blank? || snow_end_date.blank?

    if snow_start_date < start_date
      errors.add(:snow_start_date, "must be within trip dates")
    end

    if snow_end_date > end_date
      errors.add(:snow_end_date, "must be within trip dates")
    end

    if snow_end_date <= snow_start_date
      errors.add(:snow_end_date, "must be after snow start date")
    end
  end

  def at_least_one_destination
    if destinations.empty? && quotes_to_destinations.empty?
      errors.add(:base, "must select at least one destination")
    end
  end

  def at_least_one_traveller
    if travellers.reject(&:marked_for_destruction?).empty?
      errors.add(:base, "must have at least one travller")
    end
  end

  def children_must_have_adult
    return if travellers.empty?

    active_travellers = travellers.reject(&:marked_for_destruction?)
    return if active_travellers.empty?

    has_child = active_travellers.any? { |t| t.age.present? && t.age < 16 }
    has_adult = active_travellers.any? { |t| t.age.present? && t.age >= 21 }

    if has_child && !has_adult
      errors.add(:base, "Children under 16 must be travelling with an adult")
    end
  end

  def travellers_under_max_age
    return if travellers.empty?

    active_travellers = travellers.reject(&:marked_for_destruction?)
    if active_travellers.any? { |t| t.age.present? && t.age > 84 }
      errors.add(:base, "Maximum age for travellers is 84 years")
    end
  end
end
