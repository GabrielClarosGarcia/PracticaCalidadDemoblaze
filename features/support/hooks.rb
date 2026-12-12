# frozen_string_literal: true

Before do
  @selected_products = {}
  page.current_window.resize_to(1366, 900) unless suite_config.headless
rescue StandardError
  nil
end

After do
  page_factory.base_page.dismiss_open_alert
ensure
  page.reset!
end
