class ForecastsController < ApplicationController
  def index
    @locations = Location.all
    @day_offset = (params[:day] || 0).to_i.clamp(0, 29)
    @forecasts = forecast_data
    @current_date = Date.today + @day_offset
    @day_ratings = compute_day_ratings
    set_navigation_offsets
    set_previous_day_forecasts
  end

  def day
    @locations = Location.all
    @day_offset = params[:day].to_i.clamp(0, 29)
    @forecasts = forecast_data
    @current_date = Date.today + @day_offset
    set_navigation_offsets
    set_previous_day_forecasts

    render partial: "forecasts/day_panel", layout: false
  end

  private

  def forecast_data
    Rails.cache.fetch("forecasts_all", expires_in: 1.hour) do
      OpenMeteoClient.new.fetch_all
    end
  end

  # Compute an aggregate overall rating per day across all locations.
  def compute_day_ratings
    (0..29).map do |offset|
      ratings = @forecasts.values.filter_map { |days| days[offset]&.overall_rating }
      scores = ratings.filter_map { |r| { good: 2, moderate: 1, poor: 0 }[r] }

      if scores.any?
        avg = scores.sum.to_f / scores.size
        if avg >= 1.5
          :good
        elsif avg >= 0.75
          :moderate
        else
          :poor
        end
      else
        :unknown
      end
    end
  end

  def set_navigation_offsets
    @previous_day_offset = @day_offset > 0 ? @day_offset - 1 : nil
    @next_day_offset = @day_offset < 29 ? @day_offset + 1 : nil
  end

  def set_previous_day_forecasts
    if @day_offset > 0
      @previous_day_forecasts = @forecasts.transform_values { |days| days[@day_offset - 1] }
    end
  end
end
