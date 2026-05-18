# frozen_string_literal: true

require "rails_helper"

RSpec.describe WeatherForecast, type: :model do
	subject { build(:weather_forecast) }

  describe "validations" do
    it { is_expected.to validate_presence_of(:zip_code) }
  end
end
