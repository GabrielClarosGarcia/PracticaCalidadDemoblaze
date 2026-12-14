# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../lib/demoblaze/config/suite_config'
require_relative '../../../lib/demoblaze/pages/cart_page'
require_relative '../../../lib/demoblaze/pages/components/navigation_bar'

RSpec.describe Demoblaze::Pages::CartPage do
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

  subject(:cart_page) { described_class.new(session: session_double, config: config, navigation_bar: navbar) }

  describe '#initialize' do
    it 'fails fast when navigation_bar is nil' do
      expect do
        described_class.new(session: session_double, config: config, navigation_bar: nil)
      end.to raise_error(ArgumentError, /navigation_bar/i)
    end
  end

  describe '#loaded?, #sections_visible?, and #columns_visible?' do
    it 'verifies cart path, Place Order button, sections, and table columns' do
      allow(session_double).to receive(:has_current_path?).with('/cart.html', ignore_query: true, wait: 8.0)
                                                          .and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('button', text: 'Place Order', exact_text: true, visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('h2', text: 'Products', exact_text: true, visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?).with('table.table thead tr', visible: true, wait: 8.0)
                                                 .and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('table.table thead th', text: 'Title', exact_text: true, visible: true, wait: 8.0).and_return(true)

      expect(cart_page.loaded?).to be(true)
      expect(cart_page.sections_visible?(%w[Products])).to be(true)
      expect(cart_page.columns_visible?(%w[Title])).to be(true)
    end
  end

  describe '#item_count?, #items, and #entries_for?' do
    it 'checks empty and non-empty item counts and extracts complete rows' do
      row = double('CartRow')
      allow(session_double).to receive(:has_no_css?).with('#tbodyid tr', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?).with('#tbodyid tr', count: 1, visible: true, wait: 8.0)
                                                 .and_return(true)
      allow(session_double).to receive(:all).with('#tbodyid tr', visible: true).and_return([row])
      allow(row).to receive(:has_css?).with('td:nth-child(1) img', visible: true).and_return(true)
      allow(row).to receive(:has_css?).with('td:nth-child(4) a', exact_text: 'Delete', visible: true).and_return(true)
      allow(row).to receive(:find).with('td:nth-child(2)', visible: true).and_return(double(text: 'Samsung galaxy s6'))
      allow(row).to receive(:find).with('td:nth-child(3)', visible: true).and_return(double(text: '360'))

      expect(cart_page.item_count?(0)).to be(true)
      expect(cart_page.items(expected_count: 1)).to eq([{ product: 'Samsung galaxy s6', price: '360' }])
      expect(cart_page.entries_for?('Samsung galaxy s6', count: 1, price: 360)).to be(true)
    end
  end

  describe '#total_equals?, #total_empty?, #total_amount, and #total_matches_sum?' do
    it 'verifies cart total, empty total, and price sum consistency' do
      row = double('CartRow')
      allow(session_double).to receive(:has_css?).with('#totalp', exact_text: '360', visible: true, wait: 8.0)
                                                 .and_return(true)
      allow(session_double).to receive(:has_css?).with('#totalp', exact_text: '', visible: :all, wait: 8.0)
                                                 .and_return(true)
      allow(session_double).to receive(:find).with('#totalp', visible: true).and_return(double(text: '360'))
      allow(session_double).to receive(:all).with('#tbodyid tr', minimum: 1, visible: true).and_return([row])
      allow(row).to receive(:find).with('td:nth-child(3)', visible: true).and_return(double(text: '360'))

      expect(cart_page.total_equals?(360)).to be(true)
      expect(cart_page.total_empty?).to be(true)
      expect(cart_page.total_amount).to eq(360)
      expect(cart_page.total_matches_sum?).to be(true)
    end
  end

  describe '#remove_product, #remove_one_instance, and #open_place_order' do
    it 'removes a product and opens Place Order without static sleep' do
      row = double('CartRow')
      place_order_btn = double('PlaceOrderBtn')

      allow(session_double).to receive(:find).with('#tbodyid tr', text: 'Samsung galaxy s6').and_return(row)
      allow(session_double).to receive(:within).with(row).and_yield
      allow(session_double).to receive(:click_link).with('Delete')
      allow(session_double).to receive(:find)
        .with('button', text: 'Place Order', exact_text: true, visible: true).and_return(place_order_btn)
      allow(place_order_btn).to receive(:click)

      cart_page.remove_product('Samsung galaxy s6')
      cart_page.open_place_order(expect_items: false)

      expect(session_double).to have_received(:click_link).with('Delete')
      expect(place_order_btn).to have_received(:click)
    end

    it 'fails fast when remove_product receives blank name' do
      expect { cart_page.remove_product(' ') }.to raise_error(ArgumentError, /product_name/i)
    end
  end
end
