# frozen_string_literal: true

require_relative '../base_page'

module Demoblaze
  module Pages
    module Components
      class CarouselComponent < BasePage
        CAROUSEL_SELECTOR = '#carouselExampleIndicators'
        TRANSITION_SELECTOR = '#carouselExampleIndicators .carousel-item-next, ' \
                              '#carouselExampleIndicators .carousel-item-prev'

        def prepare_paused_slide(number)
          validate_slide_number(number)
          @session.find(CAROUSEL_SELECTOR, visible: true)
          pause_rotation
          select_indicator(number)
          raise Capybara::ElementNotFound, "Carousel slide #{number} did not activate" unless slide_active?(number)

          pause_rotation
        end

        def next_slide
          @session.find("#{CAROUSEL_SELECTOR} .carousel-control-next", visible: true).click
        end

        def previous_slide
          @session.find("#{CAROUSEL_SELECTOR} .carousel-control-prev", visible: true).click
        end

        def select_indicator(number)
          validate_slide_number(number)
          @session.find(indicator_selector(number), visible: true).click
        end

        def slide_active?(number)
          validate_slide_number(number)
          slide_visible?(number) && transition_finished? && indicator_active?(number)
        end

        def active_slide_index
          indicator = @session.find("#{CAROUSEL_SELECTOR} .carousel-indicators li.active", visible: true)
          indicator['data-slide-to'].to_i + 1
        end

        def slide_count
          @session.all("#{CAROUSEL_SELECTOR} .carousel-inner > .carousel-item", visible: :all).size
        end

        def hover_outside
          @session.find('#nava', visible: true).hover
        end

        def wait_for_slide?(number)
          validate_slide_number(number)
          slide_visible?(number)
        end

        private

        def validate_slide_number(number)
          raise ArgumentError, "Invalid slide number: #{number}" unless number.is_a?(Integer) && number.positive?
        end

        def pause_rotation
          @session.execute_script("jQuery('#{CAROUSEL_SELECTOR}').carousel('pause')")
        end

        def slide_selector(number)
          "#{CAROUSEL_SELECTOR} .carousel-inner > .carousel-item:nth-child(#{number}).active"
        end

        def indicator_selector(number)
          "#{CAROUSEL_SELECTOR} .carousel-indicators li[data-slide-to='#{number - 1}']"
        end

        def slide_visible?(number)
          @session.has_css?(slide_selector(number), visible: true, wait: wait_timeout)
        end

        def transition_finished?
          @session.has_no_css?(TRANSITION_SELECTOR, wait: wait_timeout)
        end

        def indicator_active?(number)
          @session.has_css?("#{indicator_selector(number)}.active", visible: true, wait: wait_timeout)
        end
      end
    end
  end
end
