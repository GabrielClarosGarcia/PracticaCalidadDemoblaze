# frozen_string_literal: true

require_relative '../base_page'

module Demoblaze
  module Pages
    module Components
      class AboutUsModal < BasePage
        VISIBLE_MODAL_SELECTOR = '#videoModal.show'
        DIALOG_SELECTOR = '#videoModal.show .modal-dialog'
        VIDEO_SELECTOR = '#videoModal.show video'
        SETTLED_TRANSFORMS = ['none', 'matrix(1, 0, 0, 1, 0, 0)'].freeze
        VALID_SOURCE_PATTERN = %r{\A(?:https?://|blob:)}i

        VIDEO_STATE_SCRIPT = <<~JS
          (() => {
            const modal = document.querySelector('#videoModal');
            const video = modal?.querySelector('video');
            const srcEl = video?.querySelector('source');
            const src = video ? (video.currentSrc || video.getAttribute('src') || srcEl?.getAttribute('src') || '') : '';
            return {
              videoExists: !!video,
              source: src,
              paused: video ? video.paused : null,
              currentTime: video ? video.currentTime : null,
              readyState: video ? video.readyState : null
            };
          })()
        JS

        def open_from(navigation_bar)
          navigation_bar.select_option('About us')
          raise Capybara::ElementNotFound, 'The About Us modal did not open' unless visible? && video_visible?
        end

        def visible? = @session.has_css?(VISIBLE_MODAL_SELECTOR, visible: true, wait: wait_timeout)
        def video_visible? = @session.has_css?('#videoModal video', visible: true, wait: wait_timeout)
        def valid_media_source? = wait_video_state? { |s| s['source'].to_s.strip.match?(VALID_SOURCE_PATTERN) }
        def metadata_loaded? = wait_video_state? { |s| s['readyState'].to_i >= 1 }
        def playing? = wait_video_state? { |s| s['paused'] == false && s['currentTime'].to_f.positive? }
        def paused? = wait_video_state? { |s| s['paused'] == true }

        def play
          click_video_control if video_state['paused']
          raise Capybara::ElementNotFound, 'About Us video did not start playing' unless playing?
        end

        def pause
          click_video_control unless video_state['paused']
          raise Capybara::ElementNotFound, 'About Us video did not pause' unless paused?
        end

        def close
          wait_until_settled
          @session.find('#videoModal .close', visible: true).click
        end

        def closed?
          @session.has_no_css?(VISIBLE_MODAL_SELECTOR, visible: true, wait: wait_timeout) && backdrop_cleared?
        end

        def playback_stopped?
          @session.has_css?('body', wait: wait_timeout) { stopped_state?(video_state) }
        end

        private

        def video_state = @session.evaluate_script(VIDEO_STATE_SCRIPT)

        def wait_video_state?
          @session.has_css?(VIDEO_SELECTOR, visible: true, wait: wait_timeout) { yield(video_state) }
        end

        def click_video_control
          return @session.find('#videoModal .vjs-big-play-button', visible: true).click if big_play_visible?
          return @session.find('#videoModal .vjs-play-control', visible: true).click if play_control_visible?

          @session.find('#videoModal video', visible: true).click
        end

        def big_play_visible? = @session.has_css?('#videoModal .vjs-big-play-button', visible: true, wait: 1)
        def play_control_visible? = @session.has_css?('#videoModal .vjs-play-control', visible: true, wait: 1)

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

        def stopped_state?(state)
          !state['videoExists'] || state['paused'] == true || state['source'].to_s.empty?
        end
      end
    end
  end
end
