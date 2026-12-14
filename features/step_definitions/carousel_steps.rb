# frozen_string_literal: true

Given('I am viewing carousel slide {int} with automatic rotation paused') do |number|
  record_action("CarouselComponent#prepare_paused_slide(#{number})")
  page_factory.carousel.prepare_paused_slide(number)
end

When('I select the next carousel slide') do
  record_action('CarouselComponent#next_slide')
  page_factory.carousel.next_slide
end

When('I select the previous carousel slide') do
  record_action('CarouselComponent#previous_slide')
  page_factory.carousel.previous_slide
end

When('I select carousel indicator {int}') do |number|
  record_action("CarouselComponent#select_indicator(#{number})")
  page_factory.carousel.select_indicator(number)
end

Then('carousel slide {int} should be active') do |number|
  record_action("CarouselComponent#slide_active?(#{number})")
  expect(page_factory.carousel.slide_active?(number)).to be(true)
end

Given('I have recorded the active carousel slide') do
  record_action('CarouselComponent#record_active_slide')
  page_factory.carousel.hover_outside
  @original_carousel_slide = page_factory.carousel.active_slide_index
  @carousel_slide_count = page_factory.carousel.slide_count
  expect(@carousel_slide_count).to eq(3)
end

When('I wait for the carousel to rotate automatically') do
  @expected_carousel_slide = (@original_carousel_slide % @carousel_slide_count) + 1
  record_action("CarouselComponent#wait_for_slide?(#{@expected_carousel_slide})")
  expect(page_factory.carousel.wait_for_slide?(@expected_carousel_slide)).to be(true)
end

Then('the carousel should have advanced to the next slide') do
  record_action("CarouselComponent#slide_active?(#{@expected_carousel_slide})")
  expect(page_factory.carousel.slide_active?(@expected_carousel_slide)).to be(true)
end
