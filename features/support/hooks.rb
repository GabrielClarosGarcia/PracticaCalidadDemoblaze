# frozen_string_literal: true

Before do
  @selected_products = {}
  page.current_window.resize_to(1366, 900) unless suite_config.headless
rescue StandardError
  nil
end

After do |scenario|
  page_factory.base_page.dismiss_open_alert
  failure_reporter.report(
    scenario: scenario,
    session: page,
    last_page_action: last_page_action,
    attach_callback: method(:attach)
  )
ensure
  page.reset!
end
