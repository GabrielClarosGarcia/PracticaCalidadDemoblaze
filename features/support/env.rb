# frozen_string_literal: true

require 'capybara/cucumber'
require 'fileutils'
require_relative '../../lib/demoblaze/config/suite_config'
require_relative '../../lib/demoblaze/support/driver_factory'
require_relative 'test_world'

FileUtils.mkdir_p(File.expand_path('../../reports/screenshots', __dir__))

config_path = File.expand_path('../../config/test_config.yml', __dir__)
suite_config = Demoblaze::Config::SuiteConfig.load(path: config_path, env: ENV)

Demoblaze::Support::DriverFactory.new.configure(suite_config)

World do
  Demoblaze::TestWorld.new(suite_config: suite_config)
end
