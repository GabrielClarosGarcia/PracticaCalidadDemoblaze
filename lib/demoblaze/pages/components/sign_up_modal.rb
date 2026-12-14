# frozen_string_literal: true

require_relative '../base_page'

module Demoblaze
  module Pages
    module Components
      class SignUpModal < BasePage
        MODAL_SELECTOR = '#signInModal'
        VISIBLE_MODAL_SELECTOR = '#signInModal.show'
        USERNAME_INPUT_SELECTOR = '#sign-username'
        PASSWORD_INPUT_SELECTOR = '#sign-password'
        USERNAME_FIELD = 'sign-username'
        PASSWORD_FIELD = 'sign-password'
        SUBMIT_BUTTON = 'Sign up'

        def open_from(navigation_bar)
          navigation_bar.select_option('Sign up')
          raise Capybara::ElementNotFound, 'The sign-up modal did not open' unless visible?
        end

        def ensure_open_from(navigation_bar)
          return if open_now?

          open_from(navigation_bar)
        end

        def visible?
          @session.has_css?(VISIBLE_MODAL_SELECTOR, visible: true, wait: wait_timeout)
        end

        def fields_visible?
          @session.within(MODAL_SELECTOR) do
            @session.has_css?(USERNAME_INPUT_SELECTOR, visible: true) &&
              @session.has_css?(PASSWORD_INPUT_SELECTOR, visible: true)
          end
        end

        def submit_button_visible?
          @session.within(MODAL_SELECTOR) do
            @session.has_button?(SUBMIT_BUTTON, exact: true, visible: true)
          end
        end

        def submit_expecting_alert(username:, password:)
          accept_alert_message { submit_credentials(username, password) }
        end

        private

        def open_now?
          @session.has_css?(VISIBLE_MODAL_SELECTOR, visible: true, wait: 1)
        end

        def submit_credentials(username, password)
          @session.within(MODAL_SELECTOR) do
            @session.fill_in USERNAME_FIELD, with: username
            @session.fill_in PASSWORD_FIELD, with: password
            @session.click_button SUBMIT_BUTTON
          end
        end
      end
    end
  end
end
