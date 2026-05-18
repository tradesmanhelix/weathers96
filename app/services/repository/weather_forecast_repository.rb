# frozen_string_literal: true

class Repository::WeatherForecastRepository < Repository::Base
  def forecast_for_zip_code(zip_code:, refresh_data:)
    cache_key = zip_code_cache_key(zip_code)

    clear_cache_for_keys([cache_key]) if refresh_data

    cache_miss = false
    forecast = Rails.cache.fetch(cache_key, expires_in: 30.minutes) do
      cache_miss = true
      weather_api_client.get_forecast_for_zip_code(zip_code: zip_code)
    end

    forecast.fresh_data = cache_miss

    forecast
  end

  private

  def weather_api_client
    @weather_api_client ||= WorldWeatherOnlineApi::WeatherByZipCodeClient.new
  end

  def zip_code_cache_key(zip_code)
    "weather_forecast/#{zip_code}"
  end
end
