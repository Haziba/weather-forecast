require "net/http"
require "json"

class OpenMeteoClient
  FORECAST_URL = "https://api.open-meteo.com/v1/forecast"
  ENSEMBLE_URL = "https://ensemble-api.open-meteo.com/v1/ensemble"

  DAILY_PARAMS = %w[
    temperature_2m_max
    temperature_2m_min
    precipitation_sum
    rain_sum
    cloud_cover_mean
    wind_speed_10m_max
    weather_code
  ].freeze

  def initialize(locations: Location.all)
    @locations = locations
  end

  def fetch_all
    standard_data = fetch_standard_batch
    ensemble_data = fetch_ensemble_batch

    @locations.each_with_object({}) do |location, result|
      standard_days = standard_data[location.slug] || []
      ensemble_days = ensemble_data[location.slug] || []

      # Take days 0..15 from standard, days 16..29 from ensemble
      combined = standard_days.first(16) + ensemble_days.drop(16).first(14)

      result[location.slug] = combined.each_with_index.map do |day_data, index|
        DayForecast.new(day_data.merge(day_offset: index))
      end
    end
  end

  private

  def fetch_standard_batch
    latitudes = @locations.map(&:lat).join(",")
    longitudes = @locations.map(&:lon).join(",")

    url = "#{FORECAST_URL}?" + URI.encode_www_form(
      latitude: latitudes,
      longitude: longitudes,
      daily: DAILY_PARAMS.join(","),
      forecast_days: 16,
      timezone: "Europe/London"
    )

    data = get_json(url)
    parse_standard_response(data)
  end

  def fetch_ensemble_batch
    latitudes = @locations.map(&:lat).join(",")
    longitudes = @locations.map(&:lon).join(",")

    url = "#{ENSEMBLE_URL}?" + URI.encode_www_form(
      latitude: latitudes,
      longitude: longitudes,
      daily: DAILY_PARAMS.join(","),
      forecast_days: 30,
      models: "gfs_seamless",
      timezone: "Europe/London"
    )

    data = get_json(url)
    parse_ensemble_response(data)
  end

  def parse_standard_response(data)
    entries = data.is_a?(Array) ? data : [ data ]

    result = {}
    entries.each_with_index do |entry, index|
      location = @locations[index]
      next unless location && entry["daily"]

      daily = entry["daily"]
      dates = daily["time"] || []

      days = dates.each_with_index.map do |date_str, day_index|
        {
          date: Date.parse(date_str),
          temperature_max: daily.dig("temperature_2m_max", day_index),
          temperature_min: daily.dig("temperature_2m_min", day_index),
          precipitation: daily.dig("precipitation_sum", day_index),
          rain: daily.dig("rain_sum", day_index),
          cloud_cover: daily.dig("cloud_cover_mean", day_index),
          wind_speed_max: daily.dig("wind_speed_10m_max", day_index),
          weather_code: daily.dig("weather_code", day_index)
        }
      end

      result[location.slug] = days
    end

    result
  end

  def parse_ensemble_response(data)
    entries = data.is_a?(Array) ? data : [ data ]

    result = {}
    entries.each_with_index do |entry, index|
      location = @locations[index]
      next unless location && entry["daily"]

      daily = entry["daily"]
      dates = daily["time"] || []

      days = dates.each_with_index.map do |date_str, day_index|
        {
          date: Date.parse(date_str),
          temperature_max: ensemble_mean(daily, "temperature_2m_max", day_index),
          temperature_min: ensemble_mean(daily, "temperature_2m_min", day_index),
          precipitation: ensemble_mean(daily, "precipitation_sum", day_index),
          rain: ensemble_mean(daily, "rain_sum", day_index),
          cloud_cover: ensemble_mean(daily, "cloud_cover_mean", day_index),
          wind_speed_max: ensemble_mean(daily, "wind_speed_10m_max", day_index),
          weather_code: ensemble_mode(daily, "weather_code", day_index)
        }
      end

      result[location.slug] = days
    end

    result
  end

  # Average across all ensemble members for a given param and day index.
  # Keys look like: temperature_2m_max, temperature_2m_max_member01, ..., temperature_2m_max_member30
  def ensemble_mean(daily, param, day_index)
    member_keys = daily.keys.select { |k| k.start_with?("#{param}_member") }

    if member_keys.any?
      values = member_keys.filter_map { |k| daily.dig(k, day_index) }
      return nil if values.empty?
      values.sum.to_f / values.size
    else
      daily.dig(param, day_index)
    end
  end

  # For weather codes, use the most common value across members.
  def ensemble_mode(daily, param, day_index)
    member_keys = daily.keys.select { |k| k.start_with?("#{param}_member") }

    if member_keys.any?
      values = member_keys.filter_map { |k| daily.dig(k, day_index) }
      return nil if values.empty?
      values.tally.max_by { |_v, count| count }&.first
    else
      daily.dig(param, day_index)
    end
  end

  def get_json(url)
    uri = URI(url)
    response = Net::HTTP.get(uri)
    JSON.parse(response)
  rescue StandardError => e
    Rails.logger.error("Open-Meteo API error: #{e.message}")
    []
  end
end
