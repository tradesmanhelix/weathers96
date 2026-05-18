# frozen_string_literal: true

require "capybara/rails"
require "capybara/rspec"

RSpec.configure do |config|
  # Use the non-JS but fast rack_test driver by default
  config.before(:each, type: :system) do
    driven_by :rack_test
  end

  # Use Firefox for JS tests
  config.before(:each, :js, type: :system) do
    driven_by :selenium, using: :firefox
  end
end

Capybara.configure do |config|
  config.test_id = "data-qa"
end
