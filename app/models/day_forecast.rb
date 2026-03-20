class DayForecast
  attr_reader :date, :day_offset, :temperature_max, :temperature_min,
              :precipitation, :rain, :cloud_cover, :wind_speed_max, :weather_code

  def initialize(attrs = {})
    @date = attrs[:date]
    @day_offset = attrs[:day_offset]
    @temperature_max = attrs[:temperature_max]&.round(1)
    @temperature_min = attrs[:temperature_min]&.round(1)
    @precipitation = attrs[:precipitation]&.round(1)
    @rain = attrs[:rain]&.round(1)
    @cloud_cover = attrs[:cloud_cover]&.round(0)
    @wind_speed_max = attrs[:wind_speed_max]&.round(0)
    @weather_code = attrs[:weather_code]
  end

  def rain_rating
    return :unknown if rain.nil?
    if rain < 1
      :good
    elsif rain < 5
      :moderate
    else
      :poor
    end
  end

  def cloud_rating
    return :unknown if cloud_cover.nil?
    if cloud_cover < 30
      :good
    elsif cloud_cover < 70
      :moderate
    else
      :poor
    end
  end

  def temp_rating
    return :unknown if temperature_max.nil?
    if temperature_max > 18
      :good
    elsif temperature_max > 12
      :moderate
    else
      :poor
    end
  end

  def wind_rating
    return :unknown if wind_speed_max.nil?
    if wind_speed_max < 20
      :good
    elsif wind_speed_max < 40
      :moderate
    else
      :poor
    end
  end

  def overall_rating
    ratings = [ rain_rating, cloud_rating, temp_rating, wind_rating ].reject { |r| r == :unknown }
    return :unknown if ratings.empty?

    scores = ratings.map { |r| { good: 2, moderate: 1, poor: 0 }[r] }
    avg = scores.sum.to_f / scores.size

    if avg >= 1.5
      :good
    elsif avg >= 0.75
      :moderate
    else
      :poor
    end
  end

  def source
    day_offset.to_i < 16 ? :forecast : :ensemble
  end
end
