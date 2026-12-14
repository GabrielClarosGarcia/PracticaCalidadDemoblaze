# frozen_string_literal: true

When('I select the {string} category') do |category|
  record_action("HomePage#select_category(#{category})")
  page_factory.home_page.select_category(category)
end

Then('the products of the selected category should be displayed') do
  record_action('HomePage#catalog_visible?')
  expect(page_factory.home_page.catalog_visible?).to be(true)
end

Then('the product {string} should be visible') do |product_name|
  record_action("HomePage#product_visible?(#{product_name})")
  expect(page_factory.home_page.product_visible?(product_name)).to be(true)
end

Then('the category should display exactly {int} products') do |quantity|
  record_action("HomePage#product_count?(#{quantity})")
  expect(page_factory.home_page.product_count?(quantity)).to be(true)
end

Then('the following category product should be displayed:') do |table|
  table.hashes.each do |row|
    product_name = row.fetch('Product')
    expected_price = row.fetch('Price')
    record_action("HomePage#product_price(#{product_name})")
    expect(page_factory.home_page.product_price(product_name)).to eq(expected_price)
  end
end

Then('the product {string} should not be displayed in the catalog') do |product_name|
  record_action("HomePage#product_absent?(#{product_name})")
  expect(page_factory.home_page.product_absent?(product_name)).to be(true)
end

Given('I am viewing the {string} category with {int} products') do |category, quantity|
  record_action("HomePage#select_category(#{category})")
  page_factory.home_page.select_category(category)
  expect(page_factory.home_page.product_count?(quantity)).to be(true)
end

When('I return to the general catalog through Home') do
  record_action("NavigationBar#select_option('Home')")
  page_factory.navigation_bar.select_option('Home')
end
