
# frozen_string_literal: true

module AboutUsVideoHelpers

  def about_us_video_state
    page.evaluate_script(<<~JS)
      (() => {
        const modal = document.querySelector('#videoModal');
        const video = modal?.querySelector('video');
        const sourceElement = video?.querySelector('source');

        return {
          modalExists: !!modal,
          modalVisible: !!modal && modal.classList.contains('show'),
          videoExists: !!video,
          source: video
            ? (
                video.currentSrc ||
                video.getAttribute('src') ||
                sourceElement?.getAttribute('src') ||
                ''
              )
            : '',
          paused: video ? video.paused : null,
          currentTime: video ? video.currentTime : null,
          readyState: video ? video.readyState : null,
          controls: video ? video.controls : null
        };
      })()
    JS
  end

  def wait_for_about_us_video(timeout: 20)
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + timeout

    loop do
      state = about_us_video_state

      return state if yield(state)

      if Process.clock_gettime(Process::CLOCK_MONOTONIC) >= deadline
        raise "Video condition not reached. State: #{state.inspect}"
      end

      sleep 0.25
    end
  end

  def click_about_us_video_control
    if page.has_css?(
      '#videoModal .vjs-big-play-button',
      visible: true
    )
      find('#videoModal .vjs-big-play-button').click

    elsif page.has_css?(
      '#videoModal .vjs-play-control',
      visible: true
    )
      find('#videoModal .vjs-play-control').click

    else
      video = find('#videoModal video', visible: true)

      page.driver.browser.action
        .move_to(video.native)
        .click
        .perform
    end
  end

end

World(AboutUsVideoHelpers)


Given('I am viewing the About Us video modal') do
  step 'I select the "About us" navigation option'
  step 'a dialog titled "About us" should be displayed'

  unless page.has_css?(
    '#videoModal.show',
    visible: true,
    wait: 10
  )
    raise 'The About Us video modal did not open'
  end

  find('#videoModal video', visible: true, wait: 10)
end


Then('the About Us video modal should be displayed') do
  unless page.has_css?(
    '#videoModal.show',
    visible: true,
    wait: 10
  )
    raise 'The About Us video modal is not displayed'
  end

  puts 'About Us video modal displayed successfully'
end


Then('the embedded video player should be displayed') do
  unless page.has_css?(
    '#videoModal video',
    visible: true,
    wait: 10
  )
    raise 'The embedded video player is not displayed'
  end

  puts 'Embedded video player verified'
end


Then('the embedded video should have a valid media source') do
  state = wait_for_about_us_video(timeout: 20) do |video|
    !video['source'].to_s.strip.empty?
  end

  source = state['source']

  unless source.match?(/\A(?:https?:\/\/|blob:)/i)
    raise "Invalid video source: #{source.inspect}"
  end

  puts "Video source verified: #{source}"
end


Then('the video metadata should be loaded') do
  state = wait_for_about_us_video(timeout: 20) do |video|
    video['readyState'].to_i >= 1
  end

  puts "Video metadata loaded. Ready state: #{state['readyState']}"
end


When('I start the About Us video') do
  state = about_us_video_state

  if state['paused']
    click_about_us_video_control
  end

  state = wait_for_about_us_video(timeout: 20) do |video|
    video['paused'] == false &&
      video['currentTime'].to_f > 0
  end

  puts "Video playback started at #{state['currentTime']} seconds"
end


Then('the video should be playing') do
  state = wait_for_about_us_video(timeout: 15) do |video|
    video['paused'] == false &&
      video['currentTime'].to_f > 0
  end

  puts "Video is playing: #{state['currentTime']} seconds"
end


When('I pause the About Us video') do
  state = about_us_video_state

  unless state['paused']
    click_about_us_video_control
  end

  wait_for_about_us_video(timeout: 15) do |video|
    video['paused'] == true
  end

  puts 'Video pause action completed'
end


Then('the video should be paused') do
  state = about_us_video_state

  unless state['paused'] == true
    raise "The video is not paused: #{state.inspect}"
  end

  puts 'Video paused successfully'
end


When('I close the About Us video modal') do
  close_button = find(
    '#videoModal .close',
    visible: true
  )

  close_button.click

  puts 'About Us video close control clicked'
end


Then('the About Us video modal should be closed') do
  modal_closed = page.has_no_css?(
    '#videoModal.show',
    visible: true,
    wait: 10
  )

  backdrop_closed = page.has_no_css?(
    '.modal-backdrop',
    visible: true,
    wait: 10
  )

  body_restored = page.has_no_css?(
    'body.modal-open',
    wait: 10
  )

  unless modal_closed && backdrop_closed && body_restored
    raise(
      "Modal closure failed. " \
      "Modal: #{modal_closed}, " \
      "Backdrop: #{backdrop_closed}, " \
      "Body: #{body_restored}"
    )
  end

  puts 'About Us modal closed successfully'
end


Then('video playback should be stopped') do
  state = wait_for_about_us_video(timeout: 10) do |video|
    !video['videoExists'] ||
      video['paused'] == true ||
      video['source'].to_s.empty?
  end

  stopped =
    !state['videoExists'] ||
    state['paused'] == true ||
    state['source'].to_s.empty?

  unless stopped
    raise "Video playback is still active: #{state.inspect}"
  end

  puts 'Video playback stopped successfully'
end
