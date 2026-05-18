# frozen_string_literal: true

RSpec.describe WorldWeatherOnlineApi::WeatherByZipCodeClient do
  include WorldWeatherOnlineApiResponseHelperModule

  subject(:described) { described_class.new }

  let(:mock_faraday) { instance_double(Faraday::Connection) }
  let(:mock_response) { instance_double(Faraday::Response, body: v1_weather_by_zip_code_response, success?: true) }

  before do
    allow(Faraday).to receive(:new).and_return(mock_faraday)
  end

  describe "#get_forecast_for_zip_code" do
    it "fetches weather JSON and parses it to a WeatherForecast object" do
      expect(mock_faraday).to receive(:get)
        .with(%r{/premium/v1/weather.ashx}, any_args)
        .and_return(mock_response)

      result = described.get_forecast_for_zip_code(zip_code: 12_345)

      expect(result).to have_attributes(
        current_temp: "78",
        temp_unit: "fahrenheit",
        today_high: "95",
        today_low: "62",
        zip_code: 12_345,
      )
    end
  end
end
