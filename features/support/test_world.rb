# frozen_string_literal: true

require 'capybara/dsl'
require 'rspec/expectations'
require_relative '../../lib/demoblaze/support/page_factory'
require_relative '../../lib/demoblaze/support/test_data_factory'

module Demoblaze
  class TestWorld
    include RSpec::Matchers
    include Capybara::DSL

    attr_reader :suite_config, :last_page_action

    def initialize(suite_config:, test_data_factory: nil)
      raise ArgumentError, 'suite_config must not be nil' if suite_config.nil?

      @suite_config = suite_config
      @test_data_factory = test_data_factory
      @last_page_action = nil
      @page_factory = nil
    end

    def page_factory
      @page_factory ||= Support::PageFactory.new(session: page, config: @suite_config)
    end

    def test_data_factory
      @test_data_factory ||= Support::TestDataFactory.new
    end

    def record_action(action)
      @last_page_action = action
    end
  end
end
