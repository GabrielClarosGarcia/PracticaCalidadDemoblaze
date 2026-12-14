# frozen_string_literal: true

require_relative '../pages/base_page'
require_relative '../pages/components/login_modal'
require_relative '../pages/components/navigation_bar'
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

      def base_page
        build(Pages::BasePage)
      end

      def navigation_bar
        build(Pages::Components::NavigationBar)
      end

      def login_modal
        build(Pages::Components::LoginModal)
      end

      def sign_up_modal
        build(Pages::Components::SignUpModal)
      end

      def home_page
        @instances[Pages::HomePage] ||= Pages::HomePage.new(
          session: @session,
          config: @config,
          navigation_bar: navigation_bar
        )
      end

      def product_page
        @instances[Pages::ProductPage] ||= Pages::ProductPage.new(
          session: @session,
          config: @config,
          navigation_bar: navigation_bar
        )
      end

      def build(page_class)
        @instances[page_class] ||= page_class.new(session: @session, config: @config)
      end
    end
  end
end
