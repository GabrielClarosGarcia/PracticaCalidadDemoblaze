# frozen_string_literal: true

Given('the shopping cart contains {int} products') do |expected_count|
  record_action("CartPage#item_count?(#{expected_count})")
  expect(page_factory.cart_page.item_count?(expected_count)).to be(true)
end

Given('I have added the following products to the shopping cart:') do |table|
  table.hashes.each do |row|
    product_name = row.fetch('Product')
    page_factory.home_page.open unless page_factory.home_page.catalog_visible?
    page_factory.home_page.open_product(product_name)
    expect(page_factory.product_page.loaded_for?(product_name)).to be(true)
    @selected_products[product_name] = page_factory.product_page.price_amount
    expect(page_factory.product_page.add_to_cart_expecting_alert).to include('Product added')
    page_factory.navigation_bar.click_brand_logo
    expect(page_factory.home_page.catalog_visible?).to be(true)
  end
end

Given('I have added the product {string} to the shopping cart {int} times') do |product_name, times|
  record_action("CartValidationSteps#add_repeated(#{product_name}, #{times})")
  page_factory.home_page.open unless page_factory.home_page.catalog_visible?
  page_factory.home_page.open_product(product_name)
  expect(page_factory.product_page.loaded_for?(product_name)).to be(true)
  @selected_products[product_name] = page_factory.product_page.price_amount
  times.times { expect(page_factory.product_page.add_to_cart_expecting_alert).to include('Product added') }
end

When('I add the selected product to the shopping cart') do
  record_action('ProductPage#add_to_cart_expecting_alert')
  expect(page_factory.product_page.add_to_cart_button_visible?).to be(true)
  expect(page_factory.product_page.add_to_cart_expecting_alert).to include('Product added')
  @selected_products[@current_product_name] = @current_product_price if @current_product_name
end

When('I add the following products from the catalog to the shopping cart:') do |table|
  table.hashes.each do |row|
    product_name = row.fetch('Product')
    page_factory.home_page.open unless page_factory.home_page.catalog_visible?
    page_factory.home_page.open_product(product_name)
    expect(page_factory.product_page.loaded_for?(product_name)).to be(true)
    @selected_products[product_name] = page_factory.product_page.price_amount
    expect(page_factory.product_page.add_to_cart_expecting_alert).to include('Product added')
    page_factory.navigation_bar.click_brand_logo
    expect(page_factory.home_page.catalog_visible?).to be(true)
  end
end

When('I add the following products by category to the shopping cart:') do |table|
  table.hashes.each do |row|
    category = row.fetch('Category')
    product_name = row.fetch('Product')
    page_factory.home_page.open unless page_factory.home_page.catalog_visible?
    page_factory.home_page.select_category(category)
    expect(page_factory.home_page.product_visible?(product_name)).to be(true)
    page_factory.home_page.open_product(product_name)
    expect(page_factory.product_page.loaded_for?(product_name)).to be(true)
    @selected_products[product_name] = page_factory.product_page.price_amount
    expect(page_factory.product_page.add_to_cart_expecting_alert).to include('Product added')
    page_factory.navigation_bar.click_brand_logo
    expect(page_factory.home_page.catalog_visible?).to be(true)
  end
end

When('I add the product {string} to the shopping cart {int} times') do |product_name, times|
  record_action("CartValidationSteps#add_repeated(#{product_name}, #{times})")
  page_factory.home_page.open unless page_factory.home_page.catalog_visible?
  page_factory.home_page.open_product(product_name)
  expect(page_factory.product_page.loaded_for?(product_name)).to be(true)
  @selected_products[product_name] = page_factory.product_page.price_amount
  times.times { expect(page_factory.product_page.add_to_cart_expecting_alert).to include('Product added') }
end

When('I remove one instance of {string} from the shopping cart') do |product_name|
  record_action("CartPage#remove_one_instance(#{product_name})")
  page_factory.cart_page.remove_one_instance(product_name)
end

When('I refresh the shopping cart page {int} times') do |times|
  record_action("CartPage#refresh_expecting_items(#{times})")
  page_factory.cart_page.refresh_expecting_items(times: times)
end

Then('the shopping cart table should display the following columns:') do |table|
  columns = table.hashes.map { |row| row.fetch('Column') }
  record_action("CartPage#columns_visible?(#{columns.join(', ')})")
  expect(page_factory.cart_page.columns_visible?(columns)).to be(true)
end

Then('the shopping cart should contain exactly {int} product(s)') do |expected_count|
  record_action("CartPage#item_count?(#{expected_count})")
  expect(page_factory.cart_page.item_count?(expected_count)).to be(true)
end

Then('the shopping cart should contain {int} products') do |expected_count|
  record_action("CartPage#item_count?(#{expected_count})")
  expect(page_factory.cart_page.item_count?(expected_count)).to be(true)
end

Then('the shopping cart should display the following products:') do |table|
  expected = table.hashes.map { |row| { product: row.fetch('Product'), price: row.fetch('Price') } }
  record_action("CartPage#items(#{expected.size})")
  actual = page_factory.cart_page.items(expected_count: expected.size)
  expect(actual).to match_array(expected)
end

Then(
  'the shopping cart should display {int} separate entries for {string} priced at {int} each'
) do |expected_count, product_name, expected_price|
  record_action("CartPage#entries_for?(#{product_name}, #{expected_count})")
  expect(page_factory.cart_page.entries_for?(product_name, count: expected_count, price: expected_price)).to be(true)
end

Then(
  'the shopping cart should display {int} entry for {string} priced at {int}'
) do |expected_count, product_name, expected_price|
  record_action("CartPage#entries_for?(#{product_name}, #{expected_count})")
  expect(page_factory.cart_page.entries_for?(product_name, count: expected_count, price: expected_price)).to be(true)
end

Then('the shopping cart total should be {int}') do |expected_total|
  record_action("CartPage#total_equals?(#{expected_total})")
  expect(page_factory.cart_page.total_equals?(expected_total)).to be(true)
end

Then('the shopping cart total should be empty') do
  record_action('CartPage#total_empty?')
  expect(page_factory.cart_page.total_empty?).to be(true)
end

Then('the shopping cart total should match the sum of all displayed product prices') do
  record_action('CartPage#total_matches_sum?')
  expect(page_factory.cart_page.total_matches_sum?).to be(true)
end
