# frozen_string_literal: true

# API docs:
# https://www.worldweatheronline.com/weather-api/api/docs/local-city-town-weather-api.aspx
class WorldWeatherOnlineApi::Base
  class << self
    def api_key
      Rails.application.credentials.dig(:world_weather_online, :api_key)
    end

    def base_url
      Rails.application.credentials.dig(:world_weather_online, :api_url)
    end
  end

  private

  def http_client
    @http_client ||= WorldWeatherOnlineApi::HttpClient.new
  end

  def response_parser
    @response_parser ||= WorldWeatherOnlineApi::ResponseParser.new
  end
end
