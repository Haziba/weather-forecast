module ForecastHelper
  def rating_class(rating)
    case rating
    when :good then "indicator--good"
    when :moderate then "indicator--moderate"
    when :poor then "indicator--poor"
    else "indicator--unknown"
    end
  end

  def comparison_arrow(current_value, previous_value, lower_is_better: true)
    return nil if current_value.nil? || previous_value.nil?

    diff = current_value - previous_value
    return tag.span("=", class: "comparison comparison--same", title: "Same as yesterday") if diff.abs < 0.1

    if lower_is_better
      if diff < 0
        tag.span("&#x25BC;".html_safe, class: "comparison comparison--improving", title: "Improving")
      else
        tag.span("&#x25B2;".html_safe, class: "comparison comparison--worsening", title: "Worsening")
      end
    else
      if diff > 0
        tag.span("&#x25B2;".html_safe, class: "comparison comparison--improving", title: "Improving")
      else
        tag.span("&#x25BC;".html_safe, class: "comparison comparison--worsening", title: "Worsening")
      end
    end
  end

  def weather_description(code)
    return "Unknown" if code.nil?

    case code.to_i
    when 0 then "Clear sky"
    when 1 then "Mainly clear"
    when 2 then "Partly cloudy"
    when 3 then "Overcast"
    when 45, 48 then "Fog"
    when 51, 53, 55 then "Drizzle"
    when 56, 57 then "Freezing drizzle"
    when 61, 63, 65 then "Rain"
    when 66, 67 then "Freezing rain"
    when 71, 73, 75 then "Snow"
    when 77 then "Snow grains"
    when 80, 81, 82 then "Rain showers"
    when 85, 86 then "Snow showers"
    when 95 then "Thunderstorm"
    when 96, 99 then "Thunderstorm with hail"
    else "Unknown"
    end
  end

  def weather_emoji(code)
    return "" if code.nil?

    case code.to_i
    when 0 then "&#x2600;&#xFE0F;"       # sun
    when 1 then "&#x1F324;&#xFE0F;"      # sun behind small cloud
    when 2 then "&#x26C5;"               # sun behind cloud
    when 3 then "&#x2601;&#xFE0F;"       # cloud
    when 45, 48 then "&#x1F32B;&#xFE0F;" # fog
    when 51, 53, 55 then "&#x1F326;&#xFE0F;" # sun behind rain cloud
    when 56, 57 then "&#x1F327;&#xFE0F;" # rain
    when 61, 63, 65 then "&#x1F327;&#xFE0F;" # rain
    when 66, 67 then "&#x1F327;&#xFE0F;" # rain
    when 71, 73, 75 then "&#x1F328;&#xFE0F;" # snow
    when 77 then "&#x1F328;&#xFE0F;"     # snow
    when 80, 81, 82 then "&#x1F327;&#xFE0F;" # rain
    when 85, 86 then "&#x1F328;&#xFE0F;" # snow
    when 95 then "&#x26C8;&#xFE0F;"      # thunder
    when 96, 99 then "&#x26C8;&#xFE0F;"  # thunder
    else ""
    end.html_safe
  end
end
