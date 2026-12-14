# frozen_string_literal: true

Given('the first catalog page is displayed with the following products:') do |table|
  expected_products = table.hashes.map { |row| row.fetch('Product') }
  record_action("HomePage#catalog_names(#{expected_products.size})")
  @first_page_products = page_factory.home_page.catalog_names(expected_products.size)
  expect(@first_page_products).to match_array(expected_products)
end

When('I select the next catalog page') do
  record_action('HomePage#go_to_next_page')
  page_factory.home_page.go_to_next_page
end

Then('the second catalog page should display {int} distinct products not present on the first page') do |quantity|
  record_action("HomePage#catalog_names(#{quantity})")
  @second_page_products = page_factory.home_page.catalog_names(quantity)
  expect(@second_page_products.uniq.size).to eq(quantity)
  expect(@first_page_products & @second_page_products).to be_empty
end

Given('I am viewing the second catalog page') do
  record_action('HomePage#go_to_next_page')
  page_factory.home_page.go_to_next_page
  @second_page_products = page_factory.home_page.catalog_names(6)
  expect(@first_page_products & @second_page_products).to be_empty
end

When('I return to the previous catalog page') do
  record_action('HomePage#go_to_previous_page')
  page_factory.home_page.go_to_previous_page
end

Then('the original catalog products should be displayed again') do
  record_action("HomePage#catalog_names(#{@first_page_products.size})")
  restored_products = page_factory.home_page.catalog_names(@first_page_products.size)
  expect(restored_products).to match_array(@first_page_products)
end
