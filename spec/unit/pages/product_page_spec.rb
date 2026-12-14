# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../lib/demoblaze/config/suite_config'
require_relative '../../../lib/demoblaze/pages/components/navigation_bar'
require_relative '../../../lib/demoblaze/pages/product_page'

RSpec.describe Demoblaze::Pages::ProductPage do
  let(:session_double) { instance_double(Capybara::Session) }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 8
    )
  end
  let(:navbar) { instance_double(Demoblaze::Pages::Components::NavigationBar) }

  subject(:product_page) { described_class.new(session: session_double, config: config, navigation_bar: navbar) }

  describe '#initialize' do
    it 'fails fast when navigation_bar is nil' do
      expect do
        described_class.new(session: session_double, config: config, navigation_bar: nil)
      end.to raise_error(ArgumentError, /navigation_bar/i)
    end
  end

  describe '#loaded_for? and #matches_details?' do
    it 'verifies exact product name and price with optional tax suffix' do
      allow(session_double).to receive(:has_css?)
        .with('#tbodyid .name', text: 'Samsung galaxy s6', exact_text: true, visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_css?)
        .with(
          '#tbodyid .price-container',
          text: /\A\$360(?:\s*\*\s*includes tax)?\z/i,
          visible: true,
          wait: 8.0
        )
        .and_return(true)

      expect(product_page.loaded_for?('Samsung galaxy s6')).to be(true)
      expect(product_page.matches_details?(name: 'Samsung galaxy s6', price: '$360')).to be(true)
    end
  end

  describe '#complete_details? and #price_amount' do
    it 'validates non-empty name, formatted price, description, and integer price amount' do
      allow(session_double).to receive(:has_css?).with('h2.name', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:find).with('h2.name').and_return(double(text: 'Samsung galaxy s6'))
      allow(session_double).to receive(:has_css?).with('h3.price-container', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:find).with('h3.price-container').and_return(double(text: '$360 *includes tax'))
      allow(session_double).to receive(:has_css?).with('#more-information p', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:find).with('#more-information p').and_return(double(text: 'Flagship phone'))

      expect(product_page.complete_details?).to be(true)
      expect(product_page.price_amount).to eq(360)
    end
  end

  describe '#add_to_cart_button_visible? and #add_to_cart_expecting_alert (QA-12)' do
    it 'checks Add to cart button visibility and captures confirmation alert deterministically' do
      allow(session_double).to receive(:has_link?).with('Add to cart', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:accept_alert).with(wait: 8.0).and_yield.and_return('Product added')
      allow(session_double).to receive(:click_link).with('Add to cart')

      expect(product_page.add_to_cart_button_visible?).to be(true)
      expect(product_page.add_to_cart_expecting_alert).to eq('Product added')
      expect(session_double).to have_received(:click_link).with('Add to cart')
    end
  end
end
