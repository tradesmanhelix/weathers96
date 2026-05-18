# frozen_string_literal: true

class WeatherForecast
  include ActiveModel::Model

  attr_accessor :current_temp,
                :fresh_data,
                :temp_unit,
                :today_high,
                :today_low,
                :zip_code

  validates :zip_code, presence: true
end
