# frozen_string_literal: true

RSpec.describe Repository::WeatherForecastRepository do
  subject(:described) { described_class.new }

  let(:mock_weather_api_client) { instance_double(WorldWeatherOnlineApi::WeatherByZipCodeClient) }
  let(:memory_store) { ActiveSupport::Cache.lookup_store(:memory_store) }

  before do
    allow(Rails).to receive(:cache).and_return(memory_store)
    Rails.cache.clear

    allow(WorldWeatherOnlineApi::WeatherByZipCodeClient).to receive(:new).and_return(mock_weather_api_client)
  end

  describe "#forecast_for_zip_code" do
    it "invokes the API client and returns a WeatherForecast" do
      expect(mock_weather_api_client).to receive(:get_forecast_for_zip_code)
        .with(zip_code: "80808")
        .and_return(WeatherForecast.new)

      expect(memory_store).not_to receive(:delete)

      described.forecast_for_zip_code(zip_code: "80808", refresh_data: false)
    end

    context "with caching" do
      it "clears the API cache when directed to do so" do
        expect(mock_weather_api_client).to receive(:get_forecast_for_zip_code)
          .with(zip_code: "80808")
          .and_return(WeatherForecast.new)

        expect(memory_store).to receive(:delete)

        described.forecast_for_zip_code(zip_code: "80808", refresh_data: true)
      end

      it "uses the cache for subsequent calls" do
        expect(mock_weather_api_client).to receive(:get_forecast_for_zip_code)
          .once
          .with(zip_code: "80808")
          .and_return(WeatherForecast.new)

        expect(memory_store).not_to receive(:delete)

        described.forecast_for_zip_code(zip_code: "80808", refresh_data: false)
        described.forecast_for_zip_code(zip_code: "80808", refresh_data: false)
      end
    end
  end
end
