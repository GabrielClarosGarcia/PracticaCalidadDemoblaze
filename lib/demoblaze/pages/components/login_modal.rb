# frozen_string_literal: true

require_relative '../base_page'

module Demoblaze
  module Pages
    module Components
      class LoginModal < BasePage
        MODAL_SELECTOR = '#logInModal'
        VISIBLE_MODAL_SELECTOR = '#logInModal.show'
        USERNAME_INPUT_SELECTOR = '#loginusername'
        PASSWORD_INPUT_SELECTOR = '#loginpassword'
        USERNAME_FIELD = 'loginusername'
        PASSWORD_FIELD = 'loginpassword'
        SUBMIT_BUTTON = 'Log in'

        def open_from(navigation_bar)
          navigation_bar.select_option('Log in')
          raise Capybara::ElementNotFound, 'The login modal did not open' unless visible?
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

        def log_in(username:, password:)
          submit_credentials(username, password)
        end

        def submit_expecting_alert(username:, password:)
          accept_alert_message { submit_credentials(username, password) }
        end

        private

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
