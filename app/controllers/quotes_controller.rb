# frozen_string_literal: true

class QuotesController < ApplicationController
  before_action :set_quote, only: [ :show, :calculate ]
  before_action :populate_form_data, only: [ :new, :create ]

  def new
    @quote = Quote.new
    @quote.travellers.build
  end

  def create
    @quote = Quote.new(quote_params)

    if @quote.save
      redirect_to quote_path(@quote), notice: "Quote created successfully."
    else
      render :new, status: :unprocessable_content
    end
  end

  def show
    @quote_options = QuoteBuilderService.call(@quote)
  end

  def calculate
    include_cruise = params[:cruise] == "true" || params[:cruise] == true
    include_snow = params[:snow] == "true" || params[:snow] == true

    if include_snow && params[:snow_start_date].present? && params[:snow_end_date].present?
      @quote.snow_start_date = params[:snow_start_date]
      @quote.snow_end_date = params[:snow_end_date]
    end

    covers = Cover.all
    results = covers.each_with_object({}) do |cover, hash|
      hash[cover.cover_type.downcase] = PremiumCalculatorService.call(@quote, cover, include_cruise: include_cruise, include_snow: include_snow)
    end

    render json: results
  end

  private

  def set_quote
    @quote = Quote.find(params[:id])
  end

  def populate_form_data
    @trip_types = TripType.all
    @destinations = Destination.all.order(:zone)
    @covers = Cover.all
    @excesses = Excess.all.order(:value)
  end

  def quote_params
    params.require(:quote).permit(
      :trip_type_id,
      :start_date,
      :end_date,
      :excess_id,
      :cover_id,
      :cruise,
      :snow,
      :snow_start_date,
      :snow_end_date,
      destination_ids: [],
      travellers_attributes: [ :id, :age, :_destroy ]
    )
  end
end
