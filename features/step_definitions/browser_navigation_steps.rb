# frozen_string_literal: true

When('I navigate back using the browser') do
  record_action('BasePage#go_back')
  page_factory.base_page.go_back
end

When('I navigate forward using the browser') do
  record_action('BasePage#go_forward')
  page_factory.base_page.go_forward
end

Then('the browser should display the path {string}') do |expected_path|
  record_action("BasePage#on_path?(#{expected_path})")
  expect(page_factory.base_page.on_path?(expected_path)).to be(true)
end

Given('I am viewing the homepage after returning from the shopping cart') do
  record_action('BrowserNavigation#return_from_cart')
  page_factory.navigation_bar.select_option('Cart')
  expect(page_factory.home_page.cart_view_visible?).to be(true)
  page_factory.base_page.go_back
  expect(page_factory.base_page.on_path?('/index.html')).to be(true)
  expect(page_factory.home_page.product_visible?('Samsung galaxy s6')).to be(true)
end

Then('the product detail should display the name {string} and price {string}') do |product_name, expected_price|
  record_action("ProductPage#matches_details?(#{product_name}, #{expected_price})")
  expect(page_factory.product_page.matches_details?(name: product_name, price: expected_price)).to be(true)
end

Given(
  'I have visited the product {string} priced at {string} and returned to the homepage'
) do |product_name, expected_price|
  record_action("HomePage#open_product(#{product_name})")
  page_factory.home_page.open_product(product_name)
  expect(page_factory.base_page.on_path?('/prod.html')).to be(true)
  expect(page_factory.product_page.matches_details?(name: product_name, price: expected_price)).to be(true)
  @previous_product_url = page_factory.base_page.current_url
  page_factory.base_page.go_back
  expect(page_factory.base_page.on_path?('/index.html')).to be(true)
  expect(page_factory.home_page.product_visible?(product_name)).to be(true)
end

Then('the previously visited product page should be restored') do
  record_action("BasePage#on_url?(#{@previous_product_url})")
  expect(@previous_product_url).not_to be_nil
  expect(page_factory.base_page.on_url?(@previous_product_url)).to be(true)
end
