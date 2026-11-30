
require 'capybara/cucumber'
require 'selenium-webdriver'
require 'uri'

Capybara.configure do |config|
  config.default_driver = :selenium_chrome
  config.app_host = 'https://www.demoblaze.com'
  config.default_max_wait_time = 10
  config.run_server = false
end

# Temporary compatibility workaround between Capybara 3.40.0 and Chrome 158+
module Chrome158StorageResetWorkaround
  private

  def execute_cdp(command, params = {})
    unless command == 'Storage.clearDataForOrigin' && params[:origin] == '*'
      return super
    end

    storage_types = Array(params[:storageTypes])
      .flat_map { |type| type.to_s.split(',') }

    super('Network.clearBrowserCookies') if storage_types.delete('cookies')

    uri = URI.parse(Capybara.app_host.to_s)

    return if storage_types.empty? || !uri.scheme || !uri.host

    origin = "#{uri.scheme}://#{uri.host}"
    origin += ":#{uri.port}" unless uri.port == uri.default_port

    super(
      command,
      params.merge(
        origin: origin,
        storageTypes: storage_types.join(',')
      )
    )
  end
end

# Apply only to the affected version
if Gem.loaded_specs.fetch('capybara').version <= Gem::Version.new('3.40.0')
  Capybara::Selenium::Driver::ChromeDriver.prepend(
    Chrome158StorageResetWorkaround
  )
end
