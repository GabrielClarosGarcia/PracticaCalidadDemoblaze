# frozen_string_literal: true

require 'capybara'

module Demoblaze
  module Pages
    class BasePage
      def initialize(session:, config:)
        raise ArgumentError, 'session must not be nil' if session.nil?
        raise ArgumentError, 'config must not be nil' if config.nil?

        @session = session
        @config = config
      end

      def visit_path(path = '/')
        @session.visit(path)
      end

      def current_path
        @session.current_path
      end

      def wait_timeout
        @config.max_wait_time
      end

      def accept_alert_message(&)
        @session.accept_alert(wait: wait_timeout, &)
      end

      def dismiss_open_alert
        @session.accept_alert(wait: 0)
        true
      rescue Capybara::ModalNotFound, Capybara::NotSupportedByDriverError
        false
      end
    end
  end
end
