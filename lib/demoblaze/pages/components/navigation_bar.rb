# frozen_string_literal: true

require_relative '../base_page'

module Demoblaze
  module Pages
    module Components
      class NavigationBar < BasePage
        NAVBAR_SELECTOR = '#navbarExample'
        BRAND_SELECTOR = '#nava'
        NAV_LINK_SELECTOR = 'a.nav-link'
        LOGIN_LINK_SELECTOR = '#login2'
        LOGOUT_LINK_SELECTOR = '#logout2'
        USERNAME_LABEL_SELECTOR = '#nameofuser'
        MODAL_TITLE_SELECTOR = '.modal.show .modal-title'

        HOME_TRIGGERS = {
          'Home' => ->(nav) { nav.select_option('Home') },
          'PRODUCT STORE' => lambda(&:click_brand_logo)
        }.freeze

        def select_option(option_name)
          normalized = option_name.to_s.strip
          raise ArgumentError, 'option_name must not be blank' if normalized.empty?

          @session.within(NAVBAR_SELECTOR) do
            @session.find(NAV_LINK_SELECTOR, text: option_pattern(normalized), visible: true).click
          end
        end

        def store_brand_visible?(brand_name)
          @session.has_css?(
            BRAND_SELECTOR,
            text: brand_name,
            exact_text: true,
            visible: true,
            wait: wait_timeout
          )
        end

        def navigation_visible?
          @session.has_css?(NAVBAR_SELECTOR, visible: true, wait: wait_timeout)
        end

        def options_visible?(option_names)
          @session.within(NAVBAR_SELECTOR) do
            option_names.all? { |option_name| option_link_visible?(option_name) }
          end
        end

        def click_brand_logo
          @session.find(BRAND_SELECTOR, visible: true).click
        end

        def return_to_homepage(trigger)
          action = HOME_TRIGGERS[trigger]
          raise ArgumentError, "Unknown homepage navigation trigger: #{trigger}" if action.nil?

          action.call(self)
        end

        def click_logout
          @session.find(LOGOUT_LINK_SELECTOR, visible: true).click
        end

        def logged_in_as?(username)
          welcome_visible?(username) && logout_visible?
        end

        def logged_out?
          login_visible? && logout_controls_hidden?
        end

        def dialog_visible?(title)
          @session.has_css?(
            MODAL_TITLE_SELECTOR,
            text: title,
            exact_text: true,
            visible: true,
            wait: wait_timeout
          )
        end

        private

        def option_link_visible?(option_name)
          @session.has_css?(
            NAV_LINK_SELECTOR,
            text: option_pattern(option_name),
            visible: true,
            wait: wait_timeout
          )
        end

        def option_pattern(option_name)
          return /\AHome(?:\s*\(current\))?\z/ if option_name == 'Home'

          /\A#{Regexp.escape(option_name)}\z/
        end

        def welcome_visible?(username)
          @session.has_css?(USERNAME_LABEL_SELECTOR, exact_text: "Welcome #{username}", wait: wait_timeout)
        end

        def logout_visible?
          @session.has_css?(LOGOUT_LINK_SELECTOR, visible: true, wait: wait_timeout)
        end

        def login_visible?
          @session.has_css?(LOGIN_LINK_SELECTOR, visible: true, wait: wait_timeout)
        end

        def logout_controls_hidden?
          @session.has_no_css?(LOGOUT_LINK_SELECTOR, visible: true, wait: wait_timeout) &&
            @session.has_no_css?(USERNAME_LABEL_SELECTOR, visible: true, wait: wait_timeout)
        end
      end
    end
  end
end
