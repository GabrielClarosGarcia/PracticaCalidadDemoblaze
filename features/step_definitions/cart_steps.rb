# frozen_string_literal: true

Given('I have added the product {string} to the cart') do |product_name|
  record_action("CartSteps#add_product(#{product_name})")
  page_factory.home_page.open unless page_factory.home_page.catalog_visible?
  page_factory.home_page.open_product(product_name)
  expect(page_factory.product_page.loaded_for?(product_name)).to be(true)
  @selected_products[product_name] = page_factory.product_page.price_amount
  expect(page_factory.product_page.add_to_cart_expecting_alert).to include('Product added')
  page_factory.navigation_bar.click_brand_logo
  expect(page_factory.home_page.catalog_visible?).to be(true)
end

When('I add the product to the cart and accept the confirmation alert') do
  record_action('ProductPage#add_to_cart_expecting_alert')
  alert_message = page_factory.product_page.add_to_cart_expecting_alert
  expect(alert_message).to include('Product added')
  @selected_products[@current_product_name] = @current_product_price if @current_product_name
end

When('I return to the main catalog') do
  record_action('NavigationBar#click_brand_logo')
  page_factory.navigation_bar.click_brand_logo
  expect(page_factory.home_page.catalog_visible?).to be(true)
end

When('I go to the shopping cart') do
  record_action("NavigationBar#select_option('Cart')")
  page_factory.navigation_bar.select_option('Cart')
  expect(page_factory.cart_page.loaded?).to be(true)
  expect(page_factory.cart_page.item_count?(@selected_products.size)).to be(true) if @selected_products.any?
end

When('I remove the product {string} from the cart') do |product_name|
  record_action("CartPage#remove_product(#{product_name})")
  page_factory.cart_page.remove_product(product_name)
  @selected_products.delete(product_name)
end

When('I reload the browser page') do
  record_action('BasePage#refresh_page')
  page_factory.base_page.refresh_page
  expect(page_factory.cart_page.loaded?).to be(true)
end

Then('the cart should display the product {string} with its name and price') do |product_name|
  record_action("CartPage#item_present?(#{product_name})")
  expected_price = @selected_products[product_name]
  expect(page_factory.cart_page.item_present?(product_name, expected_price: expected_price)).to be(true)
end

Then('the cart total should match the sum of the individual prices') do
  record_action('CartPage#total_matches_sum?')
  expect(page_factory.cart_page.total_matches_sum?).to be(true)
end

Then('the product {string} should not appear in the cart') do |product_name|
  record_action("CartPage#item_absent?(#{product_name})")
  expect(page_factory.cart_page.item_absent?(product_name)).to be(true)
end

Then('the cart total should update to match the sum of the remaining products') do
  record_action('CartPage#total_matches_sum?')
  expect(page_factory.cart_page.total_matches_sum?).to be(true)
end

Then('the product {string} should remain in the cart with its name and price') do |product_name|
  record_action("CartPage#item_present?(#{product_name})")
  expected_price = @selected_products[product_name]
  expect(page_factory.cart_page.item_present?(product_name, expected_price: expected_price)).to be(true)
end
