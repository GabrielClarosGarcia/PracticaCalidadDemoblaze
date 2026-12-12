# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../lib/demoblaze/config/suite_config'
require_relative '../../../lib/demoblaze/pages/base_page'

RSpec.describe Demoblaze::Pages::BasePage do
  let(:session_double) { instance_double(Capybara::Session) }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 6
    )
  end
  subject(:page_object) { described_class.new(session: session_double, config: config) }

  describe '#initialize' do
    it 'fails fast when session or config is nil' do
      expect { described_class.new(session: nil, config: config) }.to raise_error(ArgumentError, /session/i)
      expect { described_class.new(session: session_double, config: nil) }.to raise_error(ArgumentError, /config/i)
    end
  end

  describe '#visit_path and #current_path' do
    it 'delegates navigation and current_path to the injected session' do
      allow(session_double).to receive(:visit).with('/cart.html')
      allow(session_double).to receive(:current_path).and_return('/cart.html')

      page_object.visit_path('/cart.html')

      expect(session_double).to have_received(:visit).with('/cart.html')
      expect(page_object.current_path).to eq('/cart.html')
    end
  end

  describe '#accept_alert_message' do
    it 'uses Capybara adaptive wait timeout from config' do
      allow(session_double).to receive(:accept_alert).with(wait: 6.0).and_yield.and_return('Product added')

      triggered = false
      message = page_object.accept_alert_message { triggered = true }

      expect(triggered).to be(true)
      expect(message).to eq('Product added')
    end
  end

  describe '#dismiss_open_alert' do
    it 'returns true when an open alert is dismissed' do
      allow(session_double).to receive(:accept_alert).with(wait: 0).and_return('Unexpected alert')

      expect(page_object.dismiss_open_alert).to be(true)
    end

    it 'returns false cleanly when no alert is present' do
      allow(session_double).to receive(:accept_alert).with(wait: 0).and_raise(Capybara::ModalNotFound)

      expect(page_object.dismiss_open_alert).to be(false)
    end
  end
end
