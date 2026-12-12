# frozen_string_literal: true

require_relative '../pages/base_page'

module Demoblaze
  module Support
    class PageFactory
      def initialize(session:, config:)
        raise ArgumentError, 'session must not be nil' if session.nil?
        raise ArgumentError, 'config must not be nil' if config.nil?

        @session = session
        @config = config
        @instances = {}
      end

      def base_page
        build(Pages::BasePage)
      end

      def build(page_class)
        @instances[page_class] ||= page_class.new(session: @session, config: @config)
      end
    end
  end
end
