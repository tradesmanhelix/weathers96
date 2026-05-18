# frozen_string_literal: true

module WorldWeatherOnlineApiResponseHelperModule
  def v1_weather_by_zip_code_response
    JSON.parse(File.read("#{json_response_path}/v1_weather_by_zip_code_response.json"))
  end

  private

  def json_response_path
    Rails.root.join("spec/support/api_responses/world_weather_online")
  end
end
