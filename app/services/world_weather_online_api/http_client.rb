# frozen_string_literal: true

# API docs:
# https://www.worldweatheronline.com/weather-api/api/docs/local-city-town-weather-api.aspx
class WorldWeatherOnlineApi::HttpClient
  MAX_RETRIES = 3

  def do_api_request(endpoint:, method:, params: {}, headers: nil)
    response = nil
    retries = 0

    begin
      case method
      when :get
        params[:key] = WorldWeatherOnlineApi::Base.api_key
        params[:format] = "json"
        response = api_connection.get(endpoint, params, headers)
      else
        fail "Unsupported HTTP method: #{method}"
      end
    rescue Faraday::TooManyRequestsError
      # Slow down if we get a too many requests response
      raise unless retries < MAX_RETRIES

      retries += 1
      sleep(retries)
      retry
    end

    return api_response_normalizer.normalize_api_response(response: response)
  end

  private

  def api_connection
    # Set Faraday to use a bearer token for auth, send/receive JSON, and
    # raise an error on 4xx and 5xx responses
    @api_connection ||= Faraday.new(url: WorldWeatherOnlineApi::Base.base_url) do |builder|
      builder.request :json
      builder.response :json
      builder.response :raise_error
      builder.response :logger
    end
  end

  def api_response_normalizer
    @api_response_normalizer ||= ExternalApiUtils::ApiResponseNormalizer.new
  end
end
