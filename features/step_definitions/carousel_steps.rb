
# frozen_string_literal: true

module CarouselHelpers
  CAROUSEL_SELECTOR = '#carouselExampleIndicators'

  def carousel_selector
    CAROUSEL_SELECTOR
  end

  def carousel_slide_selector(number)
    "#{carousel_selector} .carousel-inner " \
      "> .carousel-item:nth-child(#{number}).active"
  end

  def validate_active_carousel_slide(number)
    unless page.has_css?(
      carousel_slide_selector(number),
      visible: true,
      wait: 15
    )
      raise "Carousel slide #{number} is not active"
    end

    unless page.has_no_css?(
      "#{carousel_selector} .carousel-item-next, " \
      "#{carousel_selector} .carousel-item-prev"
    )
      raise 'Carousel transition did not finish'
    end

    indicator = "#{carousel_selector} " \
                ".carousel-indicators " \
                "li[data-slide-to='#{number - 1}'].active"

    unless page.has_css?(indicator, visible: true)
      raise "Indicator #{number} is not active"
    end

    puts "Active carousel slide: #{number}"
  end

  def active_carousel_slide
    indicator = find(
      "#{carousel_selector} .carousel-indicators li.active",
      visible: true
    )

    indicator['data-slide-to'].to_i + 1
  end

  def pause_carousel_rotation
    page.execute_script(
      "jQuery('#{carousel_selector}').carousel('pause')"
    )
  end
end

World(CarouselHelpers)

Given('I am viewing carousel slide {int} with automatic rotation paused') do |number|
  find(carousel_selector, visible: true)

  pause_carousel_rotation

  find(
    "#{carousel_selector} " \
    ".carousel-indicators li[data-slide-to='#{number - 1}']",
    visible: true
  ).click

  validate_active_carousel_slide(number)
  pause_carousel_rotation
end

When('I select the next carousel slide') do
  find(
    "#{carousel_selector} .carousel-control-next",
    visible: true
  ).click
end

When('I select the previous carousel slide') do
  find(
    "#{carousel_selector} .carousel-control-prev",
    visible: true
  ).click
end

When('I select carousel indicator {int}') do |number|
  find(
    "#{carousel_selector} " \
    ".carousel-indicators li[data-slide-to='#{number - 1}']",
    visible: true
  ).click
end

Then('carousel slide {int} should be active') do |number|
  validate_active_carousel_slide(number)
end

Given('I have recorded the active carousel slide') do
  find('#nava', visible: true).hover

  @original_carousel_slide = active_carousel_slide

  @carousel_slide_count = all(
    "#{carousel_selector} .carousel-inner > .carousel-item",
    visible: :all
  ).size

  unless @carousel_slide_count == 3
    raise "Expected 3 carousel slides, " \
          "but found #{@carousel_slide_count}"
  end

  puts "Original carousel slide: #{@original_carousel_slide}"
end

When('I wait for the carousel to rotate automatically') do
  @expected_carousel_slide =
    (@original_carousel_slide % @carousel_slide_count) + 1

  unless page.has_css?(
    carousel_slide_selector(@expected_carousel_slide),
    visible: true,
    wait: 15
  )
    raise 'Carousel did not rotate automatically'
  end
end

Then('the carousel should have advanced to the next slide') do
  validate_active_carousel_slide(@expected_carousel_slide)

  puts "Automatic rotation verified: " \
       "#{@original_carousel_slide} -> " \
       "#{@expected_carousel_slide}"
end
