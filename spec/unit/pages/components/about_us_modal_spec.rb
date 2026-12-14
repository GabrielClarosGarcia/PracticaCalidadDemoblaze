# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../../lib/demoblaze/config/suite_config'
require_relative '../../../../lib/demoblaze/pages/components/about_us_modal'
require_relative '../../../../lib/demoblaze/pages/components/navigation_bar'

RSpec.describe Demoblaze::Pages::Components::AboutUsModal do
  let(:session_double) { instance_double(Capybara::Session) }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 8
    )
  end

  subject(:modal) { described_class.new(session: session_double, config: config) }

  describe '#open_from, #visible?, and #video_visible?' do
    it 'opens via NavigationBar and fails fast when modal or video does not appear' do
      navbar = instance_double(Demoblaze::Pages::Components::NavigationBar)
      allow(navbar).to receive(:select_option).with('About us')
      allow(session_double).to receive(:has_css?).with('#videoModal.show', visible: true, wait: 8.0).and_return(false)

      expect { modal.open_from(navbar) }.to raise_error(Capybara::ElementNotFound, /about us modal/i)
    end
  end

  describe 'adaptive video state queries without static sleep (QA-18)' do
    let(:playing_state) do
      { 'videoExists' => true, 'source' => 'blob:https://www.demoblaze.com/123', 'readyState' => 4,
        'paused' => false, 'currentTime' => 1.2 }
    end

    it 'verifies valid media source, metadata loaded, and playing state via Capybara adaptive wait' do
      allow(session_double).to receive(:has_css?)
        .with('#videoModal.show video', visible: true, wait: 8.0) { |&blk| blk.call(double) }
      allow(session_double).to receive(:evaluate_script).and_return(playing_state)

      expect(modal.valid_media_source?).to be(true)
      expect(modal.metadata_loaded?).to be(true)
      expect(modal.playing?).to be(true)
    end

    it 'clicks play button when paused and pauses when playing' do
      play_btn = double('PlayBtn')
      allow(session_double).to receive(:evaluate_script).and_return(
        { 'paused' => true, 'currentTime' => 0.0 },
        playing_state
      )
      allow(session_double).to receive(:has_css?).with('#videoModal .vjs-big-play-button', visible: true, wait: 1)
                                                 .and_return(true)
      allow(session_double).to receive(:find).with('#videoModal .vjs-big-play-button', visible: true)
                                             .and_return(play_btn)
      allow(play_btn).to receive(:click)
      allow(session_double).to receive(:has_css?)
        .with('#videoModal.show video', visible: true, wait: 8.0) { |&blk| blk.call(double) }

      modal.play

      expect(play_btn).to have_received(:click)
    end
  end

  describe '#close, #closed?, and #playback_stopped?' do
    it 'waits for settled transition, closes modal, and verifies stopped playback' do
      dialog_node = double('DialogNode', style: { 'transform' => 'matrix(1, 0, 0, 1, 0, 0)' })
      close_btn = double('CloseBtn')

      allow(session_double).to receive(:has_css?)
        .with('#videoModal.show .modal-dialog', visible: true, wait: 8.0) { |&blk| blk.call(dialog_node) }
      allow(session_double).to receive(:find).with('#videoModal .close', visible: true).and_return(close_btn)
      allow(close_btn).to receive(:click)
      allow(session_double).to receive(:has_no_css?).with('#videoModal.show', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_no_css?).with('.modal-backdrop', visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_no_css?).with('body.modal-open', wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?)
        .with('body', wait: 8.0) { |&blk| blk.call(double) }
      allow(session_double).to receive(:evaluate_script).and_return({ 'videoExists' => true, 'paused' => true })

      modal.close

      expect(close_btn).to have_received(:click)
      expect(modal.closed?).to be(true)
      expect(modal.playback_stopped?).to be(true)
    end
  end
end
