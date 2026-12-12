# frozen_string_literal: true

require 'capybara/dsl'
require 'rspec/expectations'
require_relative '../../lib/demoblaze/support/page_factory'

module Demoblaze
  class TestWorld
    include Capybara::DSL
    include RSpec::Matchers

    attr_reader :suite_config, :last_page_action

    def initialize(suite_config:)
      raise ArgumentError, 'suite_config must not be nil' if suite_config.nil?

      @suite_config = suite_config
      @last_page_action = nil
      @page_factory = nil
    end

    def page_factory
      @page_factory ||= Support::PageFactory.new(session: page, config: @suite_config)
    end

    def record_action(action)
      @last_page_action = action
    end
  end
end
