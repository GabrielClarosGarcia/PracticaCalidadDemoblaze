# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../../lib/demoblaze/config/suite_config'
require_relative '../../../../lib/demoblaze/pages/components/navigation_bar'
require_relative '../../../../lib/demoblaze/pages/components/sign_up_modal'

RSpec.describe Demoblaze::Pages::Components::SignUpModal do
  let(:session_double) { instance_double(Capybara::Session) }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 8
    )
  end

  subject(:modal) { described_class.new(session: session_double, config: config) }

  describe '#open_from and #ensure_open_from' do
    it 'opens via NavigationBar and fails fast if modal stays hidden' do
      navbar = instance_double(Demoblaze::Pages::Components::NavigationBar)
      allow(navbar).to receive(:select_option).with('Sign up')
      allow(session_double).to receive(:has_css?).with('#signInModal.show', visible: true, wait: 8.0).and_return(false)

      expect { modal.open_from(navbar) }.to raise_error(Capybara::ElementNotFound, /sign-up modal/i)
    end

    it 'does not reopen if already visible' do
      navbar = instance_double(Demoblaze::Pages::Components::NavigationBar)
      allow(navbar).to receive(:select_option)
      allow(session_double).to receive(:has_css?).with('#signInModal.show', visible: true, wait: 1).and_return(true)

      modal.ensure_open_from(navbar)

      expect(navbar).not_to have_received(:select_option)
    end
  end

  describe '#fields_visible? and #submit_button_visible?' do
    it 'verifies username, password, and Sign up button inside #signInModal' do
      allow(session_double).to receive(:within).with('#signInModal').and_yield
      allow(session_double).to receive(:has_css?).with('#sign-username', visible: true).and_return(true)
      allow(session_double).to receive(:has_css?).with('#sign-password', visible: true).and_return(true)
      allow(session_double).to receive(:has_button?).with('Sign up', exact: true, visible: true).and_return(true)

      expect(modal.fields_visible?).to be(true)
      expect(modal.submit_button_visible?).to be(true)
    end
  end

  describe '#submit_expecting_alert' do
    it 'fills sign-up fields and returns the alert message' do
      allow(session_double).to receive(:accept_alert).with(wait: 8.0).and_yield.and_return('Sign up successful.')
      allow(session_double).to receive(:within).with('#signInModal').and_yield
      allow(session_double).to receive(:fill_in).with('sign-username', with: 'new_user_123')
      allow(session_double).to receive(:fill_in).with('sign-password', with: 'Pass123!')
      allow(session_double).to receive(:click_button).with('Sign up')

      alert_text = modal.submit_expecting_alert(username: 'new_user_123', password: 'Pass123!')

      expect(alert_text).to eq('Sign up successful.')
    end
  end
end
