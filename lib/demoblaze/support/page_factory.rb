# frozen_string_literal: true

require_relative '../pages/base_page'
require_relative '../pages/cart_page'
require_relative '../pages/components/about_us_modal'
require_relative '../pages/components/carousel_component'
require_relative '../pages/components/contact_modal'
require_relative '../pages/components/login_modal'
require_relative '../pages/components/navigation_bar'
require_relative '../pages/components/order_modal'
require_relative '../pages/components/purchase_confirmation_dialog'
require_relative '../pages/components/sign_up_modal'
require_relative '../pages/home_page'
require_relative '../pages/product_page'

module Demoblaze
  module Support
    class PageFactory
      def initialize(session:, config:)
        raise ArgumentError, 'session must not be nil' if session.nil?
        raise ArgumentError, 'config must not be nil' if config.nil?

        @session = session
        @config = config
        @instances = {}
      end

      def base_page = build(Pages::BasePage)
      def navigation_bar = build(Pages::Components::NavigationBar)
      def login_modal = build(Pages::Components::LoginModal)
      def sign_up_modal = build(Pages::Components::SignUpModal)
      def order_modal = build(Pages::Components::OrderModal)
      def purchase_confirmation_dialog = build(Pages::Components::PurchaseConfirmationDialog)
      def contact_modal = build(Pages::Components::ContactModal)
      def about_us_modal = build(Pages::Components::AboutUsModal)
      def carousel = build(Pages::Components::CarouselComponent)

      def home_page = build_with_navbar(Pages::HomePage)
      def product_page = build_with_navbar(Pages::ProductPage)
      def cart_page = build_with_navbar(Pages::CartPage)

      def build(page_class)
        @instances[page_class] ||= page_class.new(session: @session, config: @config)
      end

      private

      def build_with_navbar(page_class)
        @instances[page_class] ||= page_class.new(
          session: @session,
          config: @config,
          navigation_bar: navigation_bar
        )
      end
    end
  end
end
