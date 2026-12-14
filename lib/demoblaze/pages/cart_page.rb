# frozen_string_literal: true

require_relative 'base_page'

module Demoblaze
  module Pages
    class CartPage < BasePage
      CART_PATH = '/cart.html'
      ROW_SELECTOR = '#tbodyid tr'
      TOTAL_SELECTOR = '#totalp'
      PLACE_ORDER_BUTTON = 'Place Order'

      attr_reader :navigation_bar

      def initialize(session:, config:, navigation_bar:)
        super(session: session, config: config)
        raise ArgumentError, 'navigation_bar must not be nil' if navigation_bar.nil?

        @navigation_bar = navigation_bar
      end

      def loaded? = on_path?(CART_PATH) && css_visible?('button', text: PLACE_ORDER_BUTTON, exact_text: true)
      def sections_visible?(sections) = sections.all? { |s| css_visible?('h2', text: s, exact_text: true) }
      def empty? = @session.has_no_css?(ROW_SELECTOR, visible: true, wait: wait_timeout)
      def item_absent?(name) = @session.has_no_css?(ROW_SELECTOR, text: name, wait: wait_timeout)
      def total_equals?(amount) = css_visible?(TOTAL_SELECTOR, exact_text: amount.to_s)
      def total_empty? = @session.has_css?(TOTAL_SELECTOR, exact_text: '', visible: :all, wait: wait_timeout)
      def total_amount = @session.find(TOTAL_SELECTOR, visible: true).text.strip.to_i

      def columns_visible?(columns)
        css_visible?('table.table thead tr') &&
          columns.all? { |col| css_visible?('table.table thead th', text: col, exact_text: true) }
      end

      def item_count?(expected_count)
        return empty? if expected_count.zero?

        css_visible?(ROW_SELECTOR, count: expected_count)
      end

      def items(expected_count: nil)
        ensure_row_count(expected_count) unless expected_count.nil?
        @session.all(ROW_SELECTOR, visible: true).map { |row| extract_row(row) }
      end

      def entries_for?(product_name, count:, price:)
        return false unless at_least_rows?(count)

        items.count { |entry| entry_matches?(entry, product_name, price) } == count
      end

      def item_present?(product_name, expected_price: nil)
        return false unless css_visible?(ROW_SELECTOR, text: product_name)

        row = extract_row(@session.find(ROW_SELECTOR, text: product_name))
        expected_price.nil? ? row[:price].to_i.positive? : row[:price].to_i == expected_price
      end

      def total_matches_sum?
        rows = @session.all(ROW_SELECTOR, minimum: 1, visible: true)
        total_equals?(rows.sum { |row| row.find('td:nth-child(3)', visible: true).text.strip.to_i })
      end

      def remove_product(product_name)
        row = @session.find(ROW_SELECTOR, text: require_non_blank(product_name))
        @session.within(row) { @session.click_link('Delete') }
      end

      def remove_one_instance(product_name)
        normalized = require_non_blank(product_name)
        matching = matching_rows(normalized)
        raise Capybara::ElementNotFound, "Expected >= 2 entries for '#{normalized}'" if matching.size < 2

        @session.within(matching.first) { @session.click_link('Delete') }
        ensure_remaining_count(normalized, matching.size - 1)
      end

      def open_place_order(expect_items: false)
        cart_total_ready? if expect_items
        @session.find('button', text: PLACE_ORDER_BUTTON, exact_text: true, visible: true).click
      end

      def refresh_expecting_items(times: 1)
        times.times do
          refresh_page
          raise Capybara::ElementNotFound, 'Cart items did not reload after refresh' unless reloaded_with_items?
        end
      end

      private

      def css_visible?(selector, **) = @session.has_css?(selector, visible: true, wait: wait_timeout, **)
      def reloaded_with_items? = on_path?(CART_PATH) && css_visible?(ROW_SELECTOR, minimum: 1)
      def at_least_rows?(count) = item_count?(count) || css_visible?(ROW_SELECTOR, minimum: count)
      def entry_matches?(entry, name, price) = entry[:product] == name && entry[:price] == price.to_s

      def require_non_blank(name)
        normalized = name.to_s.strip
        raise ArgumentError, 'product_name must not be blank' if normalized.empty?

        normalized
      end

      def ensure_row_count(count)
        raise Capybara::ElementNotFound, "Expected #{count} visible cart rows" unless item_count?(count)
      end

      def ensure_remaining_count(name, expected_count)
        return if css_visible?(ROW_SELECTOR, text: name, count: expected_count)

        raise Capybara::ElementNotFound, "Expected #{expected_count} entries for '#{name}' after deletion"
      end

      def extract_row(row)
        ensure_row_controls(row)
        { product: cell_text(row, 2), price: cell_text(row, 3) }
      end

      def cell_text(row, index) = row.find("td:nth-child(#{index})", visible: true).text.strip

      def ensure_row_controls(row)
        has_img = row.has_css?('td:nth-child(1) img', visible: true)
        has_del = row.has_css?('td:nth-child(4) a', exact_text: 'Delete', visible: true)
        raise Capybara::ElementNotFound, 'Cart row missing product image or Delete link' unless has_img && has_del
      end

      def matching_rows(product_name)
        @session.all(ROW_SELECTOR, visible: true).select { |row| cell_text(row, 2) == product_name }
      end

      def cart_total_ready?
        css_visible?(ROW_SELECTOR, minimum: 1) && css_visible?(TOTAL_SELECTOR, text: /\d+/)
      end
    end
  end
end
