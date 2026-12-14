# frozen_string_literal: true

require 'spec_helper'
require_relative '../../../lib/demoblaze/config/suite_config'
require_relative '../../../lib/demoblaze/pages/base_page'
require_relative '../../../lib/demoblaze/support/page_factory'

RSpec.describe Demoblaze::Support::PageFactory do
  let(:session_double) { instance_double(Capybara::Session) }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 10
    )
  end

  describe '#initialize' do
    it 'fails fast when session or config is nil' do
      expect { described_class.new(session: nil, config: config) }.to raise_error(ArgumentError, /session/i)
      expect { described_class.new(session: session_double, config: nil) }.to raise_error(ArgumentError, /config/i)
    end
  end

  describe '#base_page' do
    it 'injects session and config and memoizes per factory instance' do
      factory_one = described_class.new(session: session_double, config: config)
      factory_two = described_class.new(session: session_double, config: config)

      first = factory_one.base_page
      second = factory_one.base_page

      expect(first).to be_a(Demoblaze::Pages::BasePage)
      expect(first).to equal(second)
      expect(first).not_to equal(factory_two.base_page)
    end
  end

  describe '#build' do
    it 'constructs arbitrary page classes with injected session and config' do
      custom_page_class = Class.new(Demoblaze::Pages::BasePage)
      factory = described_class.new(session: session_double, config: config)

      instance = factory.build(custom_page_class)

      expect(instance).to be_a(custom_page_class)
      expect(instance.wait_timeout).to eq(10.0)
      expect(factory.build(custom_page_class)).to equal(instance)
    end
  end

  describe 'authentication component accessors' do
    it 'builds and memoizes navigation_bar, login_modal, and sign_up_modal' do
      factory = described_class.new(session: session_double, config: config)

      expect(factory.navigation_bar).to be_a(Demoblaze::Pages::Components::NavigationBar)
      expect(factory.navigation_bar).to equal(factory.navigation_bar)
      expect(factory.login_modal).to be_a(Demoblaze::Pages::Components::LoginModal)
      expect(factory.sign_up_modal).to be_a(Demoblaze::Pages::Components::SignUpModal)
    end
  end

  describe 'catalog and product page accessors' do
    it 'builds and memoizes home_page and product_page composing navigation_bar' do
      factory = described_class.new(session: session_double, config: config)

      expect(factory.home_page).to be_a(Demoblaze::Pages::HomePage)
      expect(factory.home_page.navigation_bar).to equal(factory.navigation_bar)
      expect(factory.product_page).to be_a(Demoblaze::Pages::ProductPage)
      expect(factory.product_page.navigation_bar).to equal(factory.navigation_bar)
    end
  end

  describe 'cart and checkout accessors' do
    it 'builds and memoizes cart_page, order_modal, and purchase_confirmation_dialog' do
      factory = described_class.new(session: session_double, config: config)

      expect(factory.cart_page).to be_a(Demoblaze::Pages::CartPage)
      expect(factory.cart_page.navigation_bar).to equal(factory.navigation_bar)
      expect(factory.order_modal).to be_a(Demoblaze::Pages::Components::OrderModal)
      expect(factory.purchase_confirmation_dialog).to be_a(Demoblaze::Pages::Components::PurchaseConfirmationDialog)
    end
  end

  describe 'secondary modal and carousel accessors' do
    it 'builds and memoizes contact_modal, about_us_modal, and carousel' do
      factory = described_class.new(session: session_double, config: config)

      expect(factory.contact_modal).to be_a(Demoblaze::Pages::Components::ContactModal)
      expect(factory.about_us_modal).to be_a(Demoblaze::Pages::Components::AboutUsModal)
      expect(factory.carousel).to be_a(Demoblaze::Pages::Components::CarouselComponent)
    end
  end
end
