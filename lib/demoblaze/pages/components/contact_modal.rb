# frozen_string_literal: true

require_relative '../base_page'

module Demoblaze
  module Pages
    module Components
      class ContactModal < BasePage
        MODAL_SELECTOR = '#exampleModal'
        VISIBLE_MODAL_SELECTOR = '#exampleModal.show'
        DIALOG_SELECTOR = '#exampleModal.show .modal-dialog'
        FIELD_SELECTORS = %w[#recipient-email #recipient-name #message-text].freeze
        SETTLED_TRANSFORMS = ['none', 'matrix(1, 0, 0, 1, 0, 0)'].freeze

        CLOSE_CONTROLS = {
          'header close control' => '#exampleModal.show .modal-header button.close',
          'footer Close button' => '#exampleModal.show .modal-footer button[data-dismiss="modal"]'
        }.freeze

        def fields_visible?
          @session.within(MODAL_SELECTOR) do
            FIELD_SELECTORS.all? { |selector| @session.has_css?(selector, visible: true, wait: wait_timeout) }
          end
        end

        def button_visible?(label)
          @session.within(MODAL_SELECTOR) do
            @session.has_button?(label, exact: true, visible: true, wait: wait_timeout)
          end
        end

        def fill_form(email:, name:, message:)
          @session.within(MODAL_SELECTOR) do
            @session.fill_in 'recipient-email', with: email
            @session.fill_in 'recipient-name', with: name
            @session.fill_in 'message-text', with: message
          end
        end

        def send_message_expecting_alert
          accept_alert_message do
            @session.within(MODAL_SELECTOR) { @session.click_button 'Send message' }
          end
        end

        def close_with(control_name)
          selector = CLOSE_CONTROLS.fetch(control_name) do
            raise ArgumentError, "Unsupported contact close control: '#{control_name}'"
          end
          wait_until_settled
          @session.find(selector, visible: true).click
        end

        def closed?
          @session.has_no_css?(VISIBLE_MODAL_SELECTOR, visible: true, wait: wait_timeout) &&
            backdrop_cleared?
        end

        private

        def wait_until_settled
          @session.has_css?(DIALOG_SELECTOR, visible: true, wait: wait_timeout) do |dialog|
            SETTLED_TRANSFORMS.include?(dialog.style('transform')['transform'])
          end
          nil
        end

        def backdrop_cleared?
          @session.has_no_css?('.modal-backdrop', visible: true, wait: wait_timeout) &&
            @session.has_no_css?('body.modal-open', wait: wait_timeout)
        end
      end
    end
  end
end
