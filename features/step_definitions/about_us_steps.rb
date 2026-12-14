# frozen_string_literal: true

Given('I am viewing the About Us video modal') do
  record_action('AboutUsModal#open_from')
  page_factory.about_us_modal.open_from(page_factory.navigation_bar)
  expect(page_factory.navigation_bar.dialog_visible?('About us')).to be(true)
end

Then('the About Us video modal should be displayed') do
  record_action('AboutUsModal#visible?')
  expect(page_factory.about_us_modal.visible?).to be(true)
end

Then('the embedded video player should be displayed') do
  record_action('AboutUsModal#video_visible?')
  expect(page_factory.about_us_modal.video_visible?).to be(true)
end

Then('the embedded video should have a valid media source') do
  record_action('AboutUsModal#valid_media_source?')
  expect(page_factory.about_us_modal.valid_media_source?).to be(true)
end

Then('the video metadata should be loaded') do
  record_action('AboutUsModal#metadata_loaded?')
  expect(page_factory.about_us_modal.metadata_loaded?).to be(true)
end

When('I start the About Us video') do
  record_action('AboutUsModal#play')
  page_factory.about_us_modal.play
end

Then('the video should be playing') do
  record_action('AboutUsModal#playing?')
  expect(page_factory.about_us_modal.playing?).to be(true)
end

When('I pause the About Us video') do
  record_action('AboutUsModal#pause')
  page_factory.about_us_modal.pause
end

Then('the video should be paused') do
  record_action('AboutUsModal#paused?')
  expect(page_factory.about_us_modal.paused?).to be(true)
end

When('I close the About Us video modal') do
  record_action('AboutUsModal#close')
  page_factory.about_us_modal.close
end

Then('the About Us video modal should be closed') do
  record_action('AboutUsModal#closed?')
  expect(page_factory.about_us_modal.closed?).to be(true)
end

Then('video playback should be stopped') do
  record_action('AboutUsModal#playback_stopped?')
  expect(page_factory.about_us_modal.playback_stopped?).to be(true)
end
