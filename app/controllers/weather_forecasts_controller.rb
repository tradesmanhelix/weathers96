# frozen_string_literal: true

class WeatherForecastsController < ApplicationController
  def index
    @weather_forecast = WeatherForecast.new
  end

  def find_by_zip
    @forecast = WeatherForecast.new(zip_code: params[:zip_code])

    if can_fetch_weather_for_forecast?(@forecast)
      @latest_forecast = weather_forecast_repository.forecast_for_zip_code(
        zip_code: @forecast.zip_code,
        refresh_data: false,
      )

      respond_to do |format|
        format.turbo_stream do
          return render turbo_stream: turbo_stream.update("your_forecast", partial: "weather_forecast",
                                                                           locals: {
                                                                             weather_forecast: @latest_forecast,
                                                                           },)
        end
      end
    end

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.update("enter_zip", partial: "form",
                                                              locals: { weather_forecast: @forecast },)
      end
    end
  end

  private

  def can_fetch_weather_for_forecast?(forecast)
    if forecast.valid?
      return true if ValidatesZipcode.valid?(forecast.zip_code, "US")

      forecast.errors.add(:base, "Please enter a valid US zip code")
    end

    return false
  end

  def weather_forecast_repository
    @weather_forecast_repository ||= Repository::WeatherForecastRepository.new
  end
end
