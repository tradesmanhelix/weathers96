# frozen_string_literal: true

FactoryBot.define do
  factory :weather_forecast do
    current_temp { Faker::Number.number }
    fresh_data { true }
    temp_unit { "fahrenheit" }
    today_high { Faker::Number.number }
    today_low { Faker::Number.number }
    zip_code { Faker::Address.zip }
  end
end
