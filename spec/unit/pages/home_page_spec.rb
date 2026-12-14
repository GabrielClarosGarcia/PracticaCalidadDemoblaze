# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../lib/demoblaze/config/suite_config'
require_relative '../../../lib/demoblaze/pages/components/navigation_bar'
require_relative '../../../lib/demoblaze/pages/home_page'

RSpec.describe Demoblaze::Pages::HomePage do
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

  subject(:home_page) { described_class.new(session: session_double, config: config, navigation_bar: navbar) }

  describe '#initialize' do
    it 'fails fast when navigation_bar is nil' do
      expect do
        described_class.new(session: session_double, config: config, navigation_bar: nil)
      end.to raise_error(ArgumentError, /navigation_bar/i)
    end
  end

  describe '#open and #catalog_visible?' do
    it 'visits /index.html and checks visible product cards' do
      allow(session_double).to receive(:visit).with('/index.html')
      allow(session_double).to receive(:has_css?).with('#tbodyid .card', visible: true, wait: 8.0).and_return(true)

      home_page.open

      expect(session_double).to have_received(:visit).with('/index.html')
      expect(home_page.catalog_visible?).to be(true)
    end
  end

  describe '#select_category' do
    it 'fails fast when category name is blank (QA-11)' do
      expect { home_page.select_category('  ') }.to raise_error(ArgumentError, /category/i)
    end

    it 'clicks the exact visible category item' do
      item = double('CategoryLink')
      allow(session_double).to receive(:find)
        .with('#itemc', text: 'Laptops', exact_text: true, visible: true)
        .and_return(item)
      allow(item).to receive(:click)

      home_page.select_category('Laptops')

      expect(item).to have_received(:click)
    end
  end

  describe '#product_count?, #product_visible?, #product_absent?, and #product_price' do
    it 'verifies product counts, presence, absence, and card prices using adaptive waits' do
      title = double('CardTitle')
      card = double('ProductCard')
      price_node = double('PriceNode', text: ' $360 ')

      allow(session_double).to receive(:has_css?)
        .with('#tbodyid .card', count: 7, visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('#tbodyid .card-title', text: 'Samsung galaxy s6', visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_no_css?)
        .with('#tbodyid .card-title', text: 'Sony vaio i5', exact_text: true, visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:find)
        .with('#tbodyid .card-title', text: 'Samsung galaxy s6', exact_text: true, visible: true)
        .and_return(title)
      allow(title).to receive(:ancestor).with('.card').and_return(card)
      allow(card).to receive(:find).with('h5', visible: true).and_return(price_node)

      expect(home_page.product_count?(7)).to be(true)
      expect(home_page.product_visible?('Samsung galaxy s6')).to be(true)
      expect(home_page.product_absent?('Sony vaio i5')).to be(true)
      expect(home_page.product_price('Samsung galaxy s6')).to eq('$360')
    end

    it 'fails fast when product_price receives a blank name' do
      expect { home_page.product_price('') }.to raise_error(ArgumentError, /product_name/i)
    end
  end

  describe '#catalog_cards, #catalog_names, #catalog_snapshot, and #all_cards_complete?' do
    let(:card_one) do
      node = double('CardOne')
      allow(node).to receive(:find).with('.card-title').and_return(double(text: 'Sony vaio i5'))
      allow(node).to receive(:find).with('h5').and_return(double(text: '$790'))
      allow(node).to receive(:find).with('.card-text').and_return(double(text: 'Laptop description'))
      node
    end
    let(:card_two) do
      node = double('CardTwo')
      allow(node).to receive(:find).with('.card-title').and_return(double(text: 'Samsung galaxy s6'))
      allow(node).to receive(:find).with('h5').and_return(double(text: '$360'))
      allow(node).to receive(:find).with('.card-text').and_return(double(text: 'Phone description'))
      node
    end

    it 'extracts cards, sorted snapshots, and validates completeness' do
      allow(session_double).to receive(:has_css?)
        .with('#tbodyid .card', count: 2, visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:all).with('#tbodyid .card', visible: true).and_return([card_one, card_two])

      cards = home_page.catalog_cards(2)
      snapshot = home_page.catalog_snapshot(2)

      expect(home_page.all_cards_complete?(cards, 2)).to be(true)
      expect(snapshot).to eq([
                               { name: 'Samsung galaxy s6', price: '$360' },
                               { name: 'Sony vaio i5', price: '$790' }
                             ])
    end

    it 'fails fast when expected catalog count does not render within max_wait_time (QA-11)' do
      allow(session_double).to receive(:has_css?)
        .with('#tbodyid .card', count: 9, visible: true, wait: 8.0)
        .and_return(false)

      expect { home_page.catalog_cards(9) }.to raise_error(Capybara::ElementNotFound, /9 visible catalog/)
    end

    it 'returns catalog names using max_wait_time without static sleep' do
      allow(session_double).to receive(:has_css?)
        .with('#tbodyid .card-title', count: 2, visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:all)
        .with('#tbodyid .card-title', visible: true)
        .and_return([double(text: ' A '), double(text: ' B ')])

      expect(home_page.catalog_names(2)).to eq(%w[A B])
    end
  end

  describe '#open_product, pagination, and cart landing checks' do
    it 'opens product by exact link text and supports next/previous pagination' do
      product_link = double('ProductLink')
      next_btn = double('NextBtn')
      prev_btn = double('PrevBtn')

      allow(session_double).to receive(:find)
        .with('#tbodyid .card-title a', text: 'Nokia lumia 1520', exact_text: true, visible: true)
        .and_return(product_link)
      allow(session_double).to receive(:find).with('#next2', visible: true).and_return(next_btn)
      allow(session_double).to receive(:find).with('#prev2', visible: true).and_return(prev_btn)
      allow(product_link).to receive(:click)
      allow(next_btn).to receive(:click)
      allow(prev_btn).to receive(:click)

      home_page.open_product('Nokia lumia 1520')
      home_page.go_to_next_page
      home_page.go_to_previous_page

      expect(product_link).to have_received(:click)
      expect(next_btn).to have_received(:click)
      expect(prev_btn).to have_received(:click)
    end

    it 'fails fast when open_product receives blank name' do
      expect { home_page.open_product(' ') }.to raise_error(ArgumentError, /product_name/i)
    end

    it 'verifies cart landing page and sections' do
      allow(session_double).to receive(:has_current_path?)
        .with('/cart.html', ignore_query: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('button', text: 'Place Order', exact_text: true, visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('h2', text: 'Products', exact_text: true, visible: true, wait: 8.0)
        .and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('h2', text: 'Total', exact_text: true, visible: true, wait: 8.0)
        .and_return(true)

      expect(home_page.cart_view_visible?).to be(true)
      expect(home_page.cart_sections_visible?(%w[Products Total])).to be(true)
    end
  end
end
