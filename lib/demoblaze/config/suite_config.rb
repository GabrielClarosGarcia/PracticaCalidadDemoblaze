# frozen_string_literal: true

require 'uri'
require 'yaml'

module Demoblaze
  module Config
    class ConfigurationError < StandardError; end

    class SuiteConfig
      SUPPORTED_BROWSERS = %w[chrome].freeze
      MAX_ALLOWED_WAIT = 10.0
      BOOLEAN_VALUES = {
        true => true,
        false => false,
        'true' => true,
        '1' => true,
        'false' => false,
        '0' => false
      }.freeze

      attr_reader :base_url, :browser, :headless, :max_wait_time

      def self.load(path:, env: ENV)
        raw = read_yaml(path)
        merged = merge_env(raw, env)
        new(
          base_url: merged['base_url'],
          browser: merged['browser'],
          headless: merged['headless'],
          max_wait_time: merged['max_wait_time']
        )
      end

      def self.read_yaml(path)
        raise ConfigurationError, "Configuration file not found: #{path}" unless File.file?(path)

        parsed = load_yaml_file(path)
        validate_yaml_mapping(parsed, path)
      end

      def self.load_yaml_file(path)
        YAML.safe_load_file(path)
      rescue Psych::SyntaxError => e
        raise ConfigurationError, "Invalid YAML configuration (#{path}): #{e.message}"
      end

      def self.validate_yaml_mapping(parsed, path)
        raise ConfigurationError, "Configuration file must contain a YAML mapping: #{path}" unless parsed.is_a?(Hash)

        parsed.transform_keys(&:to_s)
      end

      def self.merge_env(raw, env)
        overrides = {
          'base_url' => env.fetch('BASE_URL', raw['base_url']),
          'browser' => env.fetch('BROWSER', raw['browser']),
          'headless' => env.fetch('HEADLESS', raw['headless']),
          'max_wait_time' => env.fetch('MAX_WAIT_TIME', raw['max_wait_time'])
        }
        raw.merge(overrides)
      end

      def initialize(base_url:, browser:, headless:, max_wait_time:)
        @base_url = validate_base_url(base_url)
        @browser = validate_browser(browser)
        @headless = parse_headless(headless)
        @max_wait_time = parse_max_wait_time(max_wait_time)
        freeze
      end

      def driver_name
        @headless ? :demoblaze_chrome_headless : :demoblaze_chrome
      end

      private

      def validate_base_url(value)
        url = value.to_s.strip
        uri = parse_http_uri(url)
        raise ConfigurationError, "Invalid base_url: '#{value}'" if uri.nil?

        url
      end

      def parse_http_uri(url)
        uri = safe_parse_uri(url)
        valid_http_uri?(uri) ? uri : nil
      end

      def safe_parse_uri(url)
        return nil if url.empty?

        URI.parse(url)
      rescue URI::InvalidURIError
        nil
      end

      def valid_http_uri?(uri)
        return false if uri.nil?

        %w[http https].include?(uri.scheme) && !uri.host.to_s.empty?
      end

      def validate_browser(value)
        normalized = value.to_s.strip.downcase
        return normalized if SUPPORTED_BROWSERS.include?(normalized)

        raise ConfigurationError, "Unsupported browser '#{value}'. Supported: #{SUPPORTED_BROWSERS.join(', ')}"
      end

      def parse_headless(value)
        key = value.is_a?(String) ? value.strip.downcase : value
        return BOOLEAN_VALUES.fetch(key) if BOOLEAN_VALUES.key?(key)

        raise ConfigurationError, "Invalid headless boolean value: '#{value}'"
      end

      def parse_max_wait_time(value)
        wait = parse_numeric_wait(value)
        return wait if valid_wait_range?(wait)

        raise ConfigurationError, "Invalid max_wait_time '#{value}': must be > 0 and <= #{MAX_ALLOWED_WAIT}"
      end

      def parse_numeric_wait(value)
        Float(value)
      rescue ArgumentError, TypeError
        raise ConfigurationError, "Invalid max_wait_time '#{value}': must be numeric"
      end

      def valid_wait_range?(wait)
        wait.positive? && wait <= MAX_ALLOWED_WAIT
      end
    end
  end
end
