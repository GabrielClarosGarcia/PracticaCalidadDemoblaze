# frozen_string_literal: true

require_relative 'base_page'

module Demoblaze
  module Pages
    class ProductPage < BasePage
      NAME_SELECTOR = '#tbodyid .name'
      HEADING_NAME_SELECTOR = 'h2.name'
      PRICE_SELECTOR = '#tbodyid .price-container'
      HEADING_PRICE_SELECTOR = 'h3.price-container'
      DESCRIPTION_SELECTOR = '#more-information p'
      ADD_TO_CART_LINK = 'Add to cart'

      attr_reader :navigation_bar

      def initialize(session:, config:, navigation_bar:)
        super(session: session, config: config)
        raise ArgumentError, 'navigation_bar must not be nil' if navigation_bar.nil?

        @navigation_bar = navigation_bar
      end

      def loaded_for?(product_name)
        @session.has_css?(
          NAME_SELECTOR,
          text: product_name,
          exact_text: true,
          visible: true,
          wait: wait_timeout
        )
      end

      def matches_details?(name:, price:)
        loaded_for?(name) && matches_price?(price)
      end

      def matches_price?(expected_price)
        pattern = /\A#{Regexp.escape(expected_price)}(?:\s*\*\s*includes tax)?\z/i
        @session.has_css?(PRICE_SELECTOR, text: pattern, visible: true, wait: wait_timeout)
      end

      def complete_details?
        name_present? && price_present? && description_present?
      end

      def price_amount
        @session.find(HEADING_PRICE_SELECTOR).text[/\d+/].to_i
      end

      def add_to_cart_button_visible?
        @session.has_link?(ADD_TO_CART_LINK, visible: true, wait: wait_timeout)
      end

      def add_to_cart_expecting_alert
        accept_alert_message { @session.click_link(ADD_TO_CART_LINK) }
      end

      private

      def name_present?
        @session.has_css?(HEADING_NAME_SELECTOR, visible: true, wait: wait_timeout) &&
          !@session.find(HEADING_NAME_SELECTOR).text.strip.empty?
      end

      def price_present?
        @session.has_css?(HEADING_PRICE_SELECTOR, visible: true, wait: wait_timeout) &&
          @session.find(HEADING_PRICE_SELECTOR).text.match?(/\$\d+/)
      end

      def description_present?
        @session.has_css?(DESCRIPTION_SELECTOR, visible: true, wait: wait_timeout) &&
          !@session.find(DESCRIPTION_SELECTOR).text.strip.empty?
      end
    end
  end
end
