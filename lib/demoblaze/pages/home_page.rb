# frozen_string_literal: true

require_relative 'base_page'

module Demoblaze
  module Pages
    class HomePage < BasePage
      HOME_PATH = '/index.html'
      CART_PATH = '/cart.html'
      CATEGORY_SELECTOR = '#itemc'
      CARD_SELECTOR = '#tbodyid .card'
      CARD_TITLE_SELECTOR = '#tbodyid .card-title'
      CARD_LINK_SELECTOR = '#tbodyid .card-title a'
      PRICE_FORMAT = /\A\$\d+(?:\.\d{1,2})?\z/

      attr_reader :navigation_bar

      def initialize(session:, config:, navigation_bar:)
        super(session: session, config: config)
        raise ArgumentError, 'navigation_bar must not be nil' if navigation_bar.nil?

        @navigation_bar = navigation_bar
      end

      def open = visit_path(HOME_PATH)
      def catalog_visible? = @session.has_css?(CARD_SELECTOR, visible: true, wait: wait_timeout)
      def categories_visible?(names) = names.all? { |name| category_visible?(name) }
      def product_count?(count) = @session.has_css?(CARD_SELECTOR, count: count, visible: true, wait: wait_timeout)
      def product_visible?(name) = @session.has_css?(CARD_TITLE_SELECTOR, text: name, visible: true, wait: wait_timeout)
      def go_to_next_page = @session.find('#next2', visible: true).click
      def go_to_previous_page = @session.find('#prev2', visible: true).click
      def cart_view_visible? = on_path?(CART_PATH) && place_order_button_visible?
      def cart_sections_visible?(sections) = sections.all? { |section| cart_section_visible?(section) }

      def select_category(category_name)
        normalized = require_non_blank(category_name, 'category_name')
        @session.find(CATEGORY_SELECTOR, text: normalized, exact_text: true, visible: true).click
      end

      def product_absent?(product_name)
        @session.has_no_css?(CARD_TITLE_SELECTOR, text: product_name, exact_text: true, visible: true,
                                                  wait: wait_timeout)
      end

      def product_price(product_name)
        normalized = require_non_blank(product_name, 'product_name')
        title = @session.find(CARD_TITLE_SELECTOR, text: normalized, exact_text: true, visible: true)
        title.ancestor('.card').find('h5', visible: true).text.strip
      end

      def catalog_cards(expected_count)
        unless product_count?(expected_count)
          raise Capybara::ElementNotFound, "Expected #{expected_count} visible catalog cards"
        end

        @session.all(CARD_SELECTOR, visible: true).map { |card| extract_card(card) }
      end

      def catalog_names(expected_count)
        unless @session.has_css?(CARD_TITLE_SELECTOR, count: expected_count, visible: true, wait: wait_timeout)
          raise Capybara::ElementNotFound, "Expected #{expected_count} visible catalog titles"
        end

        @session.all(CARD_TITLE_SELECTOR, visible: true).map { |node| node.text.strip }
      end

      def catalog_snapshot(expected_count)
        catalog_cards(expected_count).map { |card| card.slice(:name, :price) }.sort_by { |card| card[:name] }
      end

      def all_cards_complete?(cards, expected_count)
        unique_names?(cards, expected_count) && cards.all? { |card| valid_card?(card) }
      end

      def open_product(product_name)
        normalized = require_non_blank(product_name, 'product_name')
        @session.find(CARD_LINK_SELECTOR, text: normalized, exact_text: true, visible: true).click
      end

      private

      def require_non_blank(value, field_name)
        normalized = value.to_s.strip
        raise ArgumentError, "#{field_name} must not be blank" if normalized.empty?

        normalized
      end

      def category_visible?(name)
        @session.has_css?(CATEGORY_SELECTOR, text: name, exact_text: true, visible: true, wait: wait_timeout)
      end

      def extract_card(card)
        {
          name: card.find('.card-title').text.strip,
          price: card.find('h5').text.strip,
          description: card.find('.card-text').text.strip
        }
      end

      def unique_names?(cards, expected_count)
        cards.size == expected_count && cards.map { |card| card[:name] }.uniq.size == expected_count
      end

      def valid_card?(card)
        !card[:name].empty? && valid_price?(card[:price]) && !card[:description].empty?
      end

      def valid_price?(price)
        price.match?(PRICE_FORMAT) && price.delete('$').to_f.positive?
      end

      def place_order_button_visible?
        @session.has_css?('button', text: 'Place Order', exact_text: true, visible: true, wait: wait_timeout)
      end

      def cart_section_visible?(section)
        @session.has_css?('h2', text: section, exact_text: true, visible: true, wait: wait_timeout)
      end
    end
  end
end
