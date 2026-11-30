require 'fileutils'

After do |scenario|
  if scenario.failed?
    begin
      FileUtils.mkdir_p('reports/screenshots')

      scenario_name = scenario.name.gsub(/[^a-zA-Z0-9_-]/, '_')
      timestamp = Time.now.strftime('%Y%m%d_%H%M%S')

      screenshot_path = "reports/screenshots/#{scenario_name}_#{timestamp}.png"

      page.save_screenshot(screenshot_path)

      puts "Failure screenshot saved: #{screenshot_path}"
    rescue StandardError => e
      warn "Could not capture screenshot: #{e.message}"
    end
  end
end