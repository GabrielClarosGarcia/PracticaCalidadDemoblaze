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

      def current_url
        @session.current_url
      end

      def title?(expected_title)
        @session.has_title?(expected_title, exact: true, wait: wait_timeout)
      end

      def on_path?(expected_path, ignore_query: true)
        @session.has_current_path?(expected_path, ignore_query: ignore_query, wait: wait_timeout)
      end

      def on_url?(expected_url)
        @session.has_current_path?(expected_url, url: true, wait: wait_timeout)
      end

      def go_back
        @session.go_back
      end

      def go_forward
        @session.go_forward
      end

      def refresh_page
        @session.refresh
      end

      def reset_session
        @session.reset!
      end

      def action_visible?(label)
        @session.has_link?(label, visible: true, wait: wait_timeout) ||
          @session.has_button?(label, visible: true, wait: wait_timeout)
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
