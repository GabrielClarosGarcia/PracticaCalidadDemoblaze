# frozen_string_literal: true

require 'spec_helper'
require_relative '../../../lib/demoblaze/config/suite_config'
require_relative '../../../lib/demoblaze/support/driver_factory'

RSpec.describe Demoblaze::Support::DriverFactory do
  let(:capybara_stub) { double('Capybara') }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 8
    )
  end

  describe '#build_chrome_options' do
    it 'adds window size for headed mode' do
      factory = described_class.new(capybara: capybara_stub)
      options = factory.build_chrome_options(headless: false)

      expect(options.args).to include('--window-size=1366,900')
      expect(options.args).not_to include('--headless=new')
    end

    it 'adds headless flags when headless is enabled' do
      factory = described_class.new(capybara: capybara_stub)
      options = factory.build_chrome_options(headless: true)

      expect(options.args).to include(
        '--headless=new',
        '--disable-gpu',
        '--no-sandbox',
        '--disable-dev-shm-usage',
        '--window-size=1366,900'
      )
    end
  end

  describe '#configure' do
    it 'registers headed and headless drivers and applies suite config to Capybara' do
      allow(capybara_stub).to receive(:register_driver)
      allow(capybara_stub).to receive(:default_driver=)
      allow(capybara_stub).to receive(:app_host=)
      allow(capybara_stub).to receive(:default_max_wait_time=)
      allow(capybara_stub).to receive(:run_server=)

      factory = described_class.new(capybara: capybara_stub)
      allow(factory).to receive(:apply_storage_reset_workaround)

      factory.configure(config)

      expect(capybara_stub).to have_received(:register_driver).with(:demoblaze_chrome)
      expect(capybara_stub).to have_received(:register_driver).with(:demoblaze_chrome_headless)
      expect(capybara_stub).to have_received(:default_driver=).with(:demoblaze_chrome_headless)
      expect(capybara_stub).to have_received(:app_host=).with('https://www.demoblaze.com')
      expect(capybara_stub).to have_received(:default_max_wait_time=).with(8.0)
      expect(capybara_stub).to have_received(:run_server=).with(false)
    end
  end

  describe Demoblaze::Support::ChromeStorageResetWorkaround do
    let(:dummy_driver_class) do
      Class.new do
        attr_reader :calls

        def initialize
          @calls = []
        end

        def execute_cdp(command, params = {})
          @calls << [command, params]
        end

        prepend Demoblaze::Support::ChromeStorageResetWorkaround
      end
    end

    it 'forwards non-wildcard CDP commands untouched' do
      driver = dummy_driver_class.new
      driver.send(:execute_cdp, 'Page.reload', ignoreCache: true)

      expect(driver.calls).to eq([['Page.reload', { ignoreCache: true }]])
    end

    it 'splits cookies and scopes wildcard storage reset to app_host origin' do
      allow(Capybara).to receive(:app_host).and_return('https://www.demoblaze.com')
      driver = dummy_driver_class.new

      driver.send(:execute_cdp, 'Storage.clearDataForOrigin', origin: '*', storageTypes: 'cookies,local_storage')

      expect(driver.calls).to eq([
                                   ['Network.clearBrowserCookies', {}],
                                   [
                                     'Storage.clearDataForOrigin',
                                     { origin: 'https://www.demoblaze.com', storageTypes: 'local_storage' }
                                   ]
                                 ])
    end
  end
end
