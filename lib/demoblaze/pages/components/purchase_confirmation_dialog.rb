# frozen_string_literal: true

require_relative '../base_page'

module Demoblaze
  module Pages
    module Components
      class PurchaseConfirmationDialog < BasePage
        DIALOG_SELECTOR = '.sweet-alert.visible'
        TITLE_SELECTOR = '.sweet-alert.visible h2'
        LEAD_SELECTOR = '.sweet-alert.visible p.lead'
        CONFIRM_BUTTON_SELECTOR = '.sweet-alert.visible button.confirm'

        def visible_with_title?(expected_title)
          @session.has_css?(DIALOG_SELECTOR, visible: true, wait: wait_timeout) &&
            title_and_body_visible?(expected_title)
        end

        def closed?
          @session.has_no_css?(DIALOG_SELECTOR, visible: true, wait: wait_timeout)
        end

        def matches_details?(expected_pairs)
          lines = lead_text.lines.map(&:strip)
          expected_pairs.all? { |field, value| lines.include?("#{field}: #{value}") }
        end

        def valid_id_and_date?
          text = lead_text
          text.match?(/^Id:\s*\d+\s*$/) && text.match?(%r{^Date:\s*\d{1,2}/\d{1,2}/\d{4}\s*$})
        end

        def amount_usd
          matched = lead_text[/^Amount:\s*(\d+)\s+USD\s*$/, 1]
          raise Capybara::ElementNotFound, 'Confirmation amount was not found' if matched.nil?

          matched.to_i
        end

        def confirm_ok
          @session.find(CONFIRM_BUTTON_SELECTOR, exact_text: 'OK', visible: true).click
        end

        private

        def title_and_body_visible?(expected_title)
          @session.has_css?(TITLE_SELECTOR, exact_text: expected_title, visible: true, wait: wait_timeout) &&
            @session.has_css?(LEAD_SELECTOR, visible: true, wait: wait_timeout)
        end

        def lead_text
          @session.find(LEAD_SELECTOR, visible: true).text
        end
      end
    end
  end
end
