# frozen_string_literal: true

require 'fileutils'
require 'json'

module Demoblaze
  module Support
    class FailureReporter
      MAX_SLUG_LENGTH = 80
      DEFAULT_SCREENSHOTS_DIR = 'reports/screenshots'

      def initialize(screenshots_dir: DEFAULT_SCREENSHOTS_DIR, clock: Time, output: Kernel)
        validate_screenshots_dir!(screenshots_dir)
        @screenshots_dir = screenshots_dir
        @clock = clock
        @output = output
      end

      def report(scenario:, session:, last_page_action: nil, attach_callback: nil)
        return nil unless scenario.failed?

        capture_screenshot(scenario.name, session, attach_callback)
        context = build_context(scenario: scenario, session: session, last_page_action: last_page_action)
        emit_context(context, attach_callback)
        context
      end

      private

      def validate_screenshots_dir!(screenshots_dir)
        return unless screenshots_dir.nil? || screenshots_dir.to_s.strip.empty?

        raise ArgumentError, 'screenshots_dir must be a non-empty path'
      end

      def capture_screenshot(scenario_name, session, attach_callback)
        FileUtils.mkdir_p(@screenshots_dir)
        path = build_screenshot_path(scenario_name)
        session.save_screenshot(path)
        attach_callback&.call(path, 'image/png')
      rescue StandardError => e
        @output.puts(JSON.generate({ 'warning' => "Screenshot capture failed: #{e.message}" }))
      end

      def build_screenshot_path(scenario_name)
        slug = sanitize_name(scenario_name)
        stamp = current_utc_time.strftime('%Y%m%d_%H%M%S')
        File.join(@screenshots_dir, "#{slug}_#{stamp}.png")
      end

      def sanitize_name(scenario_name)
        cleaned = scenario_name.to_s.downcase.gsub(/[^a-z0-9]+/, '_').gsub(/\A_+|_+\z/, '')
        truncated = cleaned[0, MAX_SLUG_LENGTH].sub(/_+\z/, '')
        truncated.empty? ? 'scenario' : truncated
      end

      def build_context(scenario:, session:, last_page_action:)
        {
          'timestamp' => current_utc_time.strftime('%Y-%m-%dT%H:%M:%SZ'),
          'scenario_name' => scenario.name.to_s,
          'status' => 'FAILED',
          'current_url' => safe_current_url(session),
          'last_page_action' => last_page_action || 'none',
          'error_message' => extract_error_message(scenario)
        }
      end

      def safe_current_url(session)
        session.current_url.to_s
      rescue StandardError
        'unavailable'
      end

      def extract_error_message(scenario)
        scenario.exception&.message || 'Unknown failure'
      end

      def emit_context(context, attach_callback)
        @output.puts(JSON.generate(context))
        attach_callback&.call(JSON.pretty_generate(context), 'text/plain')
      end

      def current_utc_time
        @clock.now.utc
      end
    end
  end
end
