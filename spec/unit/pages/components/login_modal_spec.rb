# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../../lib/demoblaze/config/suite_config'
require_relative '../../../../lib/demoblaze/pages/components/login_modal'
require_relative '../../../../lib/demoblaze/pages/components/navigation_bar'

RSpec.describe Demoblaze::Pages::Components::LoginModal do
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

  describe '#open_from' do
    it 'opens via NavigationBar and verifies modal visibility' do
      navbar = instance_double(Demoblaze::Pages::Components::NavigationBar)
      allow(navbar).to receive(:select_option).with('Log in')
      allow(session_double).to receive(:has_css?).with('#logInModal.show', visible: true, wait: 8.0).and_return(true)

      modal.open_from(navbar)

      expect(navbar).to have_received(:select_option).with('Log in')
    end

    it 'fails fast when login modal does not become visible' do
      navbar = instance_double(Demoblaze::Pages::Components::NavigationBar)
      allow(navbar).to receive(:select_option).with('Log in')
      allow(session_double).to receive(:has_css?).with('#logInModal.show', visible: true, wait: 8.0).and_return(false)

      expect { modal.open_from(navbar) }.to raise_error(Capybara::ElementNotFound, /login modal/i)
    end
  end

  describe '#fields_visible? and #submit_button_visible?' do
    it 'verifies username, password, and Log in button inside #logInModal' do
      allow(session_double).to receive(:within).with('#logInModal').and_yield
      allow(session_double).to receive(:has_css?).with('#loginusername', visible: true).and_return(true)
      allow(session_double).to receive(:has_css?).with('#loginpassword', visible: true).and_return(true)
      allow(session_double).to receive(:has_button?).with('Log in', exact: true, visible: true).and_return(true)

      expect(modal.fields_visible?).to be(true)
      expect(modal.submit_button_visible?).to be(true)
    end
  end

  describe '#log_in' do
    it 'fills credentials and clicks Log in without expecting an alert' do
      allow(session_double).to receive(:within).with('#logInModal').and_yield
      allow(session_double).to receive(:fill_in).with('loginusername', with: 'pruebaGrupo1')
      allow(session_double).to receive(:fill_in).with('loginpassword', with: '123456789')
      allow(session_double).to receive(:click_button).with('Log in')

      modal.log_in(username: 'pruebaGrupo1', password: '123456789')

      expect(session_double).to have_received(:click_button).with('Log in')
    end
  end

  describe '#submit_expecting_alert' do
    it 'submits credentials inside accept_alert and returns the alert message' do
      allow(session_double).to receive(:accept_alert).with(wait: 8.0).and_yield.and_return('Wrong password.')
      allow(session_double).to receive(:within).with('#logInModal').and_yield
      allow(session_double).to receive(:fill_in).with('loginusername', with: 'pruebaGrupo1')
      allow(session_double).to receive(:fill_in).with('loginpassword', with: 'wrong')
      allow(session_double).to receive(:click_button).with('Log in')

      alert_text = modal.submit_expecting_alert(username: 'pruebaGrupo1', password: 'wrong')

      expect(alert_text).to eq('Wrong password.')
    end
  end
end
