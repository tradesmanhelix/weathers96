# frozen_string_literal: true

class WorldWeatherOnlineApi::WeatherByZipCodeClient < WorldWeatherOnlineApi::Base
  def get_forecast_for_zip_code(**kwargs)
    zip_code = kwargs.fetch(:zip_code)

    params = {
      q: zip_code,
    }

    response_json = http_client.do_api_request(
      endpoint: "/premium/v1/weather.ashx",
      method: :get,
      params: params,
    )

    return parse_api_response_to_weather_forecast(response_json, zip_code)
  end

  private

  def parse_api_response_to_weather_forecast(json, zip_code)
    current_conditions = json[:data][:current_condition][0]
    full_forecast = json[:data][:weather][0]

    WeatherForecast.new(
      current_temp: current_conditions[:temp_F],
      temp_unit: "fahrenheit",
      today_high: full_forecast[:maxtempF],
      today_low: full_forecast[:mintempF],
      zip_code: zip_code,
    )
  end
end
