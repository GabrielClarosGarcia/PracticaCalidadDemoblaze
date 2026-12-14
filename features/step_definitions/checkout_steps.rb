# frozen_string_literal: true

CHECKOUT_FIELD_ORDER = ['Name', 'Country', 'City', 'Credit card', 'Month', 'Year'].freeze

Given('I have opened the checkout form') do
  record_action('CartPage#open_place_order')
  page_factory.cart_page.open_place_order(expect_items: @selected_products.any?)
  expect(page_factory.order_modal.ready?).to be(true)
end

Given('I have filled in the checkout form with:') do |table|
  values = table.hashes.to_h { |row| [row.fetch('Field'), row.fetch('Value')] }
  record_action('OrderModal#fill_fields')
  expect(page_factory.order_modal.visible?).to be(true)
  page_factory.order_modal.fill_fields(values)
end

When('I open the checkout form') do
  record_action('CartPage#open_place_order')
  page_factory.cart_page.open_place_order(expect_items: @selected_products.any?)
  expect(page_factory.order_modal.ready?).to be(true)
end

When(
  'I submit the checkout form with name {string}, country {string}, city {string}, ' \
  'credit card {string}, month {string}, and year {string}'
) do |*field_values|
  record_action('OrderModal#submit_expecting_alert')
  values = CHECKOUT_FIELD_ORDER.zip(field_values).to_h
  @checkout_alert = page_factory.order_modal.submit_expecting_alert(values)
end

When('I complete the checkout form with the following details:') do |table|
  values = table.hashes.to_h { |row| [row.fetch('Field'), row.fetch('Value')] }
  record_action('OrderModal#submit')
  page_factory.order_modal.fill_fields(values)
  page_factory.order_modal.submit
end

When('I close the checkout form using the {string}') do |control|
  record_action("OrderModal#close_with(#{control})")
  page_factory.order_modal.close_with(control)
  expect(page_factory.order_modal.closed?).to be(true)
end

Then('the checkout form should display the total {string}') do |expected_total|
  record_action("OrderModal#total_displayed?(#{expected_total})")
  expect(page_factory.order_modal.total_displayed?(expected_total)).to be(true)
end

Then('the checkout form should display the total {string} without an amount') do |expected_label|
  record_action("OrderModal#total_without_amount?(#{expected_label})")
  expect(page_factory.order_modal.total_without_amount?(expected_label)).to be(true)
end

Then('the checkout form should display the following input fields:') do |table|
  fields = table.hashes.map { |row| row.fetch('Field') }
  record_action("OrderModal#fields_visible?(#{fields.join(', ')})")
  expect(page_factory.order_modal.fields_visible?(fields)).to be(true)
end

Then('the checkout form should display the following controls:') do |table|
  controls = table.hashes.map { |row| row.fetch('Control') }
  record_action("OrderModal#controls_visible?(#{controls.join(', ')})")
  expect(page_factory.order_modal.controls_visible?(controls)).to be(true)
end

Then('the checkout alert should be {string}') do |expected_alert|
  expect(@checkout_alert).to eq(expected_alert)
end

Then('the checkout form should remain open') do
  record_action('OrderModal#visible?')
  expect(page_factory.order_modal.visible?).to be(true)
end

Then('the checkout form should be closed') do
  record_action('OrderModal#closed?')
  expect(page_factory.order_modal.closed?).to be(true)
end

Then('the checkout form fields should contain the following values:') do |table|
  expected = table.hashes.to_h { |row| [row.fetch('Field'), row.fetch('Value')] }
  record_action('OrderModal#field_values')
  expect(page_factory.order_modal.field_values(expected.keys)).to eq(expected)
end

Given('I have a product in the cart for checkout') do
  record_action("CheckoutSteps#prepare_single_item('Samsung galaxy s6')")
  page_factory.home_page.open_product('Samsung galaxy s6')
  expect(page_factory.product_page.loaded_for?('Samsung galaxy s6')).to be(true)
  @selected_products['Samsung galaxy s6'] = page_factory.product_page.price_amount
  expect(page_factory.product_page.add_to_cart_expecting_alert).to include('Product added')
end

Then('the checkout cart should contain only {string} priced at {int} USD') do |product, amount|
  record_action("CartPage#items(#{product}, #{amount})")
  expect(page_factory.cart_page.items(expected_count: 1)).to eq([{ product: product, price: amount.to_s }])
  expect(page_factory.cart_page.total_equals?(amount)).to be(true)
end
