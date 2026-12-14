# frozen_string_literal: true

require 'spec_helper'
require 'capybara'
require_relative '../../../../lib/demoblaze/config/suite_config'
require_relative '../../../../lib/demoblaze/pages/components/carousel_component'

RSpec.describe Demoblaze::Pages::Components::CarouselComponent do
  let(:session_double) { instance_double(Capybara::Session) }
  let(:config) do
    Demoblaze::Config::SuiteConfig.new(
      base_url: 'https://www.demoblaze.com',
      browser: 'chrome',
      headless: true,
      max_wait_time: 8
    )
  end

  subject(:carousel) { described_class.new(session: session_double, config: config) }

  describe '#select_indicator and #prepare_paused_slide' do
    it 'fails fast when slide number is <= 0' do
      expect { carousel.select_indicator(0) }.to raise_error(ArgumentError, /slide number/i)
      expect { carousel.prepare_paused_slide(-1) }.to raise_error(ArgumentError, /slide number/i)
    end

    it 'pauses rotation and clicks the requested slide indicator' do
      indicator = double('Indicator')
      allow(session_double).to receive(:find).with('#carouselExampleIndicators', visible: true)
      allow(session_double).to receive(:execute_script).with("jQuery('#carouselExampleIndicators').carousel('pause')")
      allow(session_double).to receive(:find)
        .with("#carouselExampleIndicators .carousel-indicators li[data-slide-to='1']", visible: true)
        .and_return(indicator)
      allow(indicator).to receive(:click)
      allow(session_double).to receive(:has_css?)
        .with('#carouselExampleIndicators .carousel-inner > .carousel-item:nth-child(2).active',
              visible: true, wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_no_css?)
        .with('#carouselExampleIndicators .carousel-item-next, #carouselExampleIndicators .carousel-item-prev',
              wait: 8.0).and_return(true)
      allow(session_double).to receive(:has_css?)
        .with("#carouselExampleIndicators .carousel-indicators li[data-slide-to='1'].active",
              visible: true, wait: 8.0).and_return(true)

      carousel.prepare_paused_slide(2)

      expect(indicator).to have_received(:click)
    end
  end

  describe '#next_slide, #previous_slide, #active_slide_index, #slide_count, and #hover_outside' do
    it 'controls slides and reads active slide index and total count' do
      next_btn = double('NextBtn')
      prev_btn = double('PrevBtn')
      brand = double('Brand')
      active_indicator = { 'data-slide-to' => '1' }

      allow(session_double).to receive(:find)
        .with('#carouselExampleIndicators .carousel-control-next', visible: true).and_return(next_btn)
      allow(session_double).to receive(:find)
        .with('#carouselExampleIndicators .carousel-control-prev', visible: true).and_return(prev_btn)
      allow(session_double).to receive(:find).with('#nava', visible: true).and_return(brand)
      allow(session_double).to receive(:find)
        .with('#carouselExampleIndicators .carousel-indicators li.active', visible: true).and_return(active_indicator)
      allow(session_double).to receive(:all)
        .with('#carouselExampleIndicators .carousel-inner > .carousel-item', visible: :all)
        .and_return([double, double, double])
      allow(next_btn).to receive(:click)
      allow(prev_btn).to receive(:click)
      allow(brand).to receive(:hover)

      carousel.next_slide
      carousel.previous_slide
      carousel.hover_outside

      expect(carousel.active_slide_index).to eq(2)
      expect(carousel.slide_count).to eq(3)
    end
  end
end
