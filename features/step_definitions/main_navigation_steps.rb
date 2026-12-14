# frozen_string_literal: true

When('I select the {string} navigation option') do |option|
  record_action("NavigationBar#select_option(#{option})")
  page_factory.navigation_bar.select_option(option)
end

Then('the shopping cart page should be displayed') do
  record_action('CartPage#loaded?')
  expect(page_factory.cart_page.loaded?).to be(true)
end

Then('the following shopping cart sections should be displayed:') do |table|
  sections = table.hashes.map { |row| row.fetch('Section') }
  record_action("CartPage#sections_visible?(#{sections.join(', ')})")
  expect(page_factory.cart_page.sections_visible?(sections)).to be(true)
end

Given('I am viewing the shopping cart page') do
  record_action("NavigationBar#select_option('Cart')")
  page_factory.navigation_bar.select_option('Cart')
  expect(page_factory.cart_page.loaded?).to be(true)
end

When('I return to the homepage using {string}') do |navigation|
  record_action("NavigationBar#return_to_homepage(#{navigation})")
  page_factory.navigation_bar.return_to_homepage(navigation)
  expect(page_factory.base_page.on_path?('/index.html')).to be(true)
end

Then('a dialog titled {string} should be displayed') do |expected_title|
  record_action("NavigationBar#dialog_visible?(#{expected_title})")
  expect(page_factory.navigation_bar.dialog_visible?(expected_title)).to be(true)
end
