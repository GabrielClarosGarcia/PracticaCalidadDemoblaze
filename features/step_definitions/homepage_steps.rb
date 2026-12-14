# frozen_string_literal: true

Given('I am using the store as a guest') do
  record_action('BasePage#reset_session')
  page_factory.base_page.reset_session
end

When('I open the Demoblaze homepage') do
  record_action('HomePage#open')
  page_factory.home_page.open
end

Then('the page title should be {string}') do |expected_title|
  record_action("BasePage#title?(#{expected_title})")
  expect(page_factory.base_page.title?(expected_title)).to be(true)
end

Then('the store name should be {string}') do |expected_name|
  record_action("NavigationBar#store_brand_visible?(#{expected_name})")
  expect(page_factory.navigation_bar.store_brand_visible?(expected_name)).to be(true)
end

Then('the main navigation should be displayed') do
  record_action('NavigationBar#navigation_visible?')
  expect(page_factory.navigation_bar.navigation_visible?).to be(true)
end

Then('the product catalog should be displayed') do
  record_action('HomePage#catalog_visible?')
  expect(page_factory.home_page.catalog_visible?).to be(true)
end

Then('the following navigation options should be displayed:') do |table|
  options = table.hashes.map { |row| row.fetch('Option') }
  record_action("NavigationBar#options_visible?(#{options.join(', ')})")
  expect(page_factory.navigation_bar.options_visible?(options)).to be(true)
end

Then('the following product categories should be displayed:') do |table|
  categories = table.hashes.map { |row| row.fetch('Category') }
  record_action("HomePage#categories_visible?(#{categories.join(', ')})")
  expect(page_factory.home_page.categories_visible?(categories)).to be(true)
end
