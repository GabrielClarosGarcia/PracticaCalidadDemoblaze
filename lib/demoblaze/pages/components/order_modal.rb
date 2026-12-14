# frozen_string_literal: true

require_relative '../base_page'

module Demoblaze
  module Pages
    module Components
      class OrderModal < BasePage
        MODAL_SELECTOR = '#orderModal.show'
        DIALOG_SELECTOR = '#orderModal.show .modal-dialog'
        SETTLED_TRANSFORMS = ['none', 'matrix(1, 0, 0, 1, 0, 0)'].freeze
        TITLE_SELECTOR = '#orderModal.show #orderModalLabel'
        TOTAL_SELECTOR = '#orderModal.show #totalm'
        FOOTER_BUTTON_SELECTOR = '#orderModal.show .modal-footer button'
        HEADER_CLOSE_SELECTOR = '#orderModal.show .modal-header button.close'

        FIELD_SPECS = {
          'Name' => { id: 'name', label: 'Name:' },
          'Country' => { id: 'country', label: 'Country:' },
          'City' => { id: 'city', label: 'City:' },
          'Credit card' => { id: 'card', label: 'Credit card:' },
          'Month' => { id: 'month', label: 'Month:' },
          'Year' => { id: 'year', label: 'Year:' }
        }.freeze

        CONTROL_SELECTORS = {
          'Close' => [FOOTER_BUTTON_SELECTOR, { exact_text: 'Close' }],
          'Purchase' => [FOOTER_BUTTON_SELECTOR, { exact_text: 'Purchase' }],
          'Header close button' => [HEADER_CLOSE_SELECTOR, {}]
        }.freeze

        CLOSE_CONTROLS = {
          'footer Close button' => [FOOTER_BUTTON_SELECTOR, { exact_text: 'Close' }],
          'header close button' => [HEADER_CLOSE_SELECTOR, {}]
        }.freeze

        def visible?
          @session.has_css?(MODAL_SELECTOR, visible: true, wait: wait_timeout) &&
            @session.has_css?(TITLE_SELECTOR, exact_text: 'Place order', visible: true, wait: wait_timeout)
        end

        def ready?
          visible? &&
            @session.has_css?("#{MODAL_SELECTOR} #name", visible: true, wait: wait_timeout) &&
            fully_shown?
        end

        def closed? = @session.has_no_css?(MODAL_SELECTOR, visible: true, wait: wait_timeout) && backdrop_cleared?

        def total_displayed?(expected_text)
          @session.has_css?(TOTAL_SELECTOR, exact_text: expected_text, visible: true, wait: wait_timeout)
        end

        def total_without_amount?(label)
          total_displayed?(label) && !@session.find(TOTAL_SELECTOR, visible: true).text.match?(/\d/)
        end

        def total_amount
          text = @session.find(TOTAL_SELECTOR, visible: true).text.strip
          matched = text[/Total:\s*(\d+)/, 1]
          raise Capybara::ElementNotFound, "Missing numeric checkout total in '#{text}'" if matched.nil?

          matched.to_i
        end

        def fields_visible?(names)
          @session.within(MODAL_SELECTOR) { names.all? { |name| field_pair_visible?(fetch_field_spec(name)) } }
        end

        def controls_visible?(names) = names.all? { |name| control_visible?(name) }

        def fill_fields(values_by_label)
          @session.within(MODAL_SELECTOR) do
            values_by_label.each { |label, value| @session.fill_in(fetch_field_spec(label)[:id], with: value) }
          end
        end

        def field_values(field_names)
          @session.within(MODAL_SELECTOR) do
            field_names.to_h { |label| [label, @session.find("##{fetch_field_spec(label)[:id]}", visible: true).value] }
          end
        end

        def submit
          @session.within(MODAL_SELECTOR) do
            @session.find('.modal-footer button', exact_text: 'Purchase', visible: true).click
          end
        end

        def submit_expecting_alert(values_by_label)
          fill_fields(values_by_label)
          accept_alert_message { submit }
        end

        def close_with(control_name)
          selector, opts = CLOSE_CONTROLS.fetch(control_name) do
            raise ArgumentError, "Unsupported checkout close control: '#{control_name}'"
          end
          @session.find(selector, visible: true, **opts).click
        end

        private

        def fully_shown?
          @session.has_css?(DIALOG_SELECTOR, visible: true, wait: wait_timeout) do |dialog|
            SETTLED_TRANSFORMS.include?(dialog.style('transform')['transform'])
          end
        end

        def backdrop_cleared?
          @session.has_no_css?('.modal-backdrop', visible: true, wait: wait_timeout) &&
            @session.has_no_css?('body.modal-open', wait: wait_timeout)
        end

        def fetch_field_spec(field_name)
          FIELD_SPECS.fetch(field_name) { raise ArgumentError, "Unknown checkout field: '#{field_name}'" }
        end

        def field_pair_visible?(spec)
          @session.has_css?('label', exact_text: spec[:label], visible: true, wait: wait_timeout) &&
            @session.has_css?("input##{spec[:id]}", visible: true, wait: wait_timeout)
        end

        def control_visible?(control_name)
          selector, opts = CONTROL_SELECTORS.fetch(control_name) do
            raise ArgumentError, "Unknown checkout control: '#{control_name}'"
          end
          @session.has_css?(selector, visible: true, wait: wait_timeout, **opts)
        end
      end
    end
  end
end
