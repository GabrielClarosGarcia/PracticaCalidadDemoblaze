# frozen_string_literal: true

require 'fileutils'

Before do
  @selected_products = {}
  page.current_window.resize_to(1366, 900)
rescue StandardError
  nil
end

After do |scenario|
  screenshots_dir = File.join(Dir.pwd, 'screenshots')
  FileUtils.mkdir_p(screenshots_dir)

  tc_tag = scenario.source_tag_names.find { |tag| tag.match?(/^@TC\d+$/i) }&.delete('@')
  status = scenario.failed? ? 'failed' : 'passed'
  base_name = tc_tag || scenario.name.downcase.gsub(/[^a-z0-9]+/, '_').gsub(/^_|_$/, '')
  timestamp = Time.now.strftime('%Y%m%d_%H%M%S')
  screenshot_path = File.join(screenshots_dir, "#{base_name}_#{status}_#{timestamp}.png")

  begin
    page.save_screenshot(screenshot_path)
    attach(screenshot_path, 'image/png')
  rescue StandardError => e
    warn "Could not capture screenshot for '#{scenario.name}': #{e.message}"
  end
end
