# frozen_string_literal: true

RSpec.describe "weather forecast search", type: :system, js: true do
  let(:mock_forecast_repo) { instance_double(Repository::WeatherForecastRepository) }
  let(:latest_forecast) { build(:weather_forecast) }
  let(:cached_forecast) { build(:weather_forecast, fresh_data: false) }

  before do
    allow(Repository::WeatherForecastRepository).to receive(:new).and_return(mock_forecast_repo)
  end

  context "with a valid zip code" do
    it "displays the weather for the given zip code" do
      expect(mock_forecast_repo).to receive(:forecast_for_zip_code)
        .with(zip_code: "27703", refresh_data: false)
        .and_return(latest_forecast)

      visit root_path

      expect(page).to have_text("Check the Weather")
      fill_in("zip_code", with: "27703")
      click_button("Get Weather")

      expect(page).to have_text(latest_forecast.current_temp)
      expect(page).to have_text(latest_forecast.today_high)
      expect(page).to have_text(latest_forecast.today_low)
    end

    it "indicates when the cache was used" do
      expect(mock_forecast_repo).to receive(:forecast_for_zip_code)
        .with(zip_code: "27703", refresh_data: false)
        .and_return(cached_forecast)

      visit root_path

      expect(page).to have_text("Check the Weather")
      fill_in("zip_code", with: "27703")
      click_button("Get Weather")

      expect(page).to have_text(cached_forecast.current_temp)
      expect(page).to have_text(cached_forecast.today_high)
      expect(page).to have_text(cached_forecast.today_low)
      expect(page).to have_text("Cached data used")
    end
  end
end
