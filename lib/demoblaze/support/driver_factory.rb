# frozen_string_literal: true

require 'capybara'
require 'selenium-webdriver'
require 'uri'

module Demoblaze
  module Support
    module ChromeStorageResetWorkaround
      private

      def execute_cdp(command, params = {})
        return super unless wildcard_storage_clear?(command, params)

        build_storage_reset_commands(command, params).each do |cdp_command, cdp_params|
          super(cdp_command, cdp_params)
        end
      end

      def wildcard_storage_clear?(command, params)
        command == 'Storage.clearDataForOrigin' && params[:origin] == '*'
      end

      def build_storage_reset_commands(command, params)
        storage_types = split_storage_types(params[:storageTypes])
        commands = []
        commands << ['Network.clearBrowserCookies', {}] if storage_types.delete('cookies')

        origin_command = build_origin_command(command, params, storage_types)
        commands << origin_command if origin_command
        commands
      end

      def build_origin_command(command, params, storage_types)
        return nil if storage_types.empty?

        origin = resolve_origin(Capybara.app_host)
        return nil if origin.nil?

        [command, params.merge(origin: origin, storageTypes: storage_types.join(','))]
      end

      def split_storage_types(raw_types)
        Array(raw_types).flat_map { |entry| entry.to_s.split(',') }
      end

      def resolve_origin(app_host)
        uri = URI.parse(app_host.to_s)
        return nil unless valid_origin_uri?(uri)

        format_origin(uri)
      end

      def valid_origin_uri?(uri)
        !uri.scheme.nil? && !uri.host.nil?
      end

      def format_origin(uri)
        port_suffix = uri.port == uri.default_port ? '' : ":#{uri.port}"
        "#{uri.scheme}://#{uri.host}#{port_suffix}"
      end
    end

    class DriverFactory
      WINDOW_SIZE_ARG = '--window-size=1366,900'
      HEADLESS_ARGS = %w[--headless=new --disable-gpu --no-sandbox --disable-dev-shm-usage].freeze
      WORKAROUND_MAX_CAPYBARA = Gem::Version.new('3.40.0')

      def initialize(capybara: Capybara, options_class: Selenium::WebDriver::Chrome::Options)
        @capybara = capybara
        @options_class = options_class
      end

      def configure(config)
        register_chrome_driver(:demoblaze_chrome, headless: false)
        register_chrome_driver(:demoblaze_chrome_headless, headless: true)
        apply_storage_reset_workaround
        apply_capybara_settings(config)
      end

      def build_chrome_options(headless:)
        options = @options_class.new
        options.add_argument(WINDOW_SIZE_ARG)
        HEADLESS_ARGS.each { |arg| options.add_argument(arg) } if headless
        options
      end

      private

      def register_chrome_driver(name, headless:)
        options = build_chrome_options(headless: headless)
        @capybara.register_driver(name) do |app|
          Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
        end
      end

      def apply_capybara_settings(config)
        @capybara.default_driver = config.driver_name
        @capybara.app_host = config.base_url
        @capybara.default_max_wait_time = config.max_wait_time
        @capybara.run_server = false
      end

      def apply_storage_reset_workaround
        return unless affected_capybara_version?

        prepend_workaround(Capybara::Selenium::Driver::ChromeDriver)
      end

      def affected_capybara_version?
        spec = Gem.loaded_specs['capybara']
        !spec.nil? && spec.version <= WORKAROUND_MAX_CAPYBARA
      end

      def prepend_workaround(driver_class)
        driver_class.prepend(ChromeStorageResetWorkaround) unless driver_class < ChromeStorageResetWorkaround
      end
    end
  end
end
