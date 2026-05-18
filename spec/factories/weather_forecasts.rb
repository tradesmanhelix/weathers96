# frozen_string_literal: true

FactoryBot.define do
  factory :weather_forecast do
    zip_code { Faker::Address.zip }
  end
end
