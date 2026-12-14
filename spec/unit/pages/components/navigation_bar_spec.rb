# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../../lib/demoblaze/config/suite_config'
require_relative '../../../../lib/demoblaze/pages/components/navigation_bar'

RSpec.describe Demoblaze::Pages::Components::NavigationBar do
  let(:session_double) { instance_double(Capybara::Session) }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 8
    )
  end

  subject(:navbar) { described_class.new(session: session_double, config: config) }

  describe '#select_option' do
    it 'fails fast when option_name is blank' do
      expect { navbar.select_option('  ') }.to raise_error(ArgumentError, /option_name/i)
    end

    it 'clicks the matching visible navigation link inside #navbarExample' do
      link_double = double('NavLink')
      allow(session_double).to receive(:within).with('#navbarExample').and_yield
      allow(session_double).to receive(:find)
        .with('a.nav-link', text: /\ALog\ in\z/, visible: true)
        .and_return(link_double)
      allow(link_double).to receive(:click)

      navbar.select_option('Log in')

      expect(link_double).to have_received(:click)
    end

    it 'matches Home with optional (current) suffix' do
      link_double = double('HomeLink')
      allow(session_double).to receive(:within).with('#navbarExample').and_yield
      allow(session_double).to receive(:find)
        .with('a.nav-link', text: /\AHome(?:\s*\(current\))?\z/, visible: true)
        .and_return(link_double)
      allow(link_double).to receive(:click)

      navbar.select_option('Home')

      expect(link_double).to have_received(:click)
    end
  end

  describe '#click_logout' do
    it 'clicks the visible logout link' do
      logout_link = double('LogoutLink')
      allow(session_double).to receive(:find).with('#logout2', visible: true).and_return(logout_link)
      allow(logout_link).to receive(:click)

      navbar.click_logout

      expect(logout_link).to have_received(:click)
    end
  end

  describe '#logged_in_as?' do
    it 'returns true when welcome label and logout option are visible' do
      allow(session_double).to receive(:has_css?)
        .with('#nameofuser', exact_text: 'Welcome pruebaGrupo1', wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('#logout2', visible: true, wait: 8.0)
        .and_return(true)

      expect(navbar.logged_in_as?('pruebaGrupo1')).to be(true)
    end
  end

  describe '#logged_out?' do
    it 'returns true when login is visible and logout controls are hidden' do
      allow(session_double).to receive(:has_css?).with('#login2', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_no_css?).with('#logout2', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_no_css?).with('#nameofuser', visible: true, wait: 8.0).and_return(true)

      expect(navbar.logged_out?).to be(true)
    end
  end

  describe '#dialog_visible?' do
    it 'checks visible modal title with exact text' do
      allow(session_double).to receive(:has_css?)
        .with('.modal.show .modal-title', text: 'Log in', exact_text: true, visible: true, wait: 8.0)
        .and_return(true)

      expect(navbar.dialog_visible?('Log in')).to be(true)
    end
  end

  describe 'store brand, options, and homepage navigation' do
    it 'verifies store brand, navbar visibility, and option list' do
      allow(session_double).to receive(:has_css?)
        .with('#nava', text: 'PRODUCT STORE', exact_text: true, visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_css?).with('#navbarExample', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:within).with('#navbarExample').and_yield
      allow(session_double).to receive(:has_css?)
        .with('a.nav-link', text: /\AHome(?:\s*\(current\))?\z/, visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('a.nav-link', text: /\ACart\z/, visible: true, wait: 8.0)
        .and_return(true)

      expect(navbar.store_brand_visible?('PRODUCT STORE')).to be(true)
      expect(navbar.navigation_visible?).to be(true)
      expect(navbar.options_visible?(%w[Home Cart])).to be(true)
    end

    it 'returns to homepage via PRODUCT STORE logo and fails fast on unknown trigger' do
      brand_logo = double('BrandLogo')
      allow(session_double).to receive(:find).with('#nava', visible: true).and_return(brand_logo)
      allow(brand_logo).to receive(:click)

      navbar.return_to_homepage('PRODUCT STORE')

      expect(brand_logo).to have_received(:click)
      expect { navbar.return_to_homepage('Unknown') }.to raise_error(ArgumentError, /navigation/i)
    end
  end
end
