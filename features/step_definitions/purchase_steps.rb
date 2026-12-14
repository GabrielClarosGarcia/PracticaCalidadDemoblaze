# frozen_string_literal: true

DEFAULT_CHECKOUT_DETAILS = {
  'Name' => 'Test Customer',
  'Country' => 'Bolivia',
  'City' => 'Cochabamba',
  'Credit card' => '4111111111111111',
  'Month' => '12',
  'Year' => '2028'
}.freeze

Given('I have recorded the shopping cart total of {int}') do |expected_total|
  record_action("CartPage#total_equals?(#{expected_total})")
  expect(page_factory.cart_page.total_equals?(expected_total)).to be(true)
  @recorded_cart_total = page_factory.cart_page.total_amount
end

Given('I have submitted a valid purchase from the shopping cart') do
  record_action('PurchaseSteps#submit_valid_purchase')
  page_factory.navigation_bar.select_option('Cart')
  expect(page_factory.cart_page.loaded?).to be(true)
  page_factory.cart_page.open_place_order(expect_items: @selected_products.any?)
  expect(page_factory.order_modal.ready?).to be(true)
  page_factory.order_modal.fill_fields(DEFAULT_CHECKOUT_DETAILS)
  page_factory.order_modal.submit
  expect(page_factory.purchase_confirmation_dialog.visible_with_title?('Thank you for your purchase!')).to be(true)
end

Given('I have completed and confirmed a purchase with valid checkout details') do
  record_action('PurchaseSteps#complete_and_confirm_purchase')
  page_factory.navigation_bar.select_option('Cart')
  expect(page_factory.cart_page.loaded?).to be(true)
  page_factory.cart_page.open_place_order(expect_items: @selected_products.any?)
  expect(page_factory.order_modal.ready?).to be(true)
  page_factory.order_modal.fill_fields(DEFAULT_CHECKOUT_DETAILS)
  page_factory.order_modal.submit
  expect(page_factory.purchase_confirmation_dialog.visible_with_title?('Thank you for your purchase!')).to be(true)
  page_factory.purchase_confirmation_dialog.confirm_ok
  expect(page_factory.base_page.on_path?('/index.html')).to be(true)
  expect(page_factory.home_page.catalog_visible?).to be(true)
  @selected_products = {}
end

When('I record the checkout form total') do
  record_action('OrderModal#total_amount')
  @recorded_checkout_total = page_factory.order_modal.total_amount
end

When('I confirm the purchase dialog') do
  record_action('PurchaseConfirmationDialog#confirm_ok')
  page_factory.purchase_confirmation_dialog.confirm_ok
end

Then('no purchase confirmation should be displayed') do
  record_action('PurchaseConfirmationDialog#closed?')
  expect(page_factory.purchase_confirmation_dialog.closed?).to be(true)
end

Then('the purchase confirmation dialog should be displayed with title {string}') do |expected_title|
  record_action("PurchaseConfirmationDialog#visible_with_title?(#{expected_title})")
  expect(page_factory.purchase_confirmation_dialog.visible_with_title?(expected_title)).to be(true)
end

Then('the purchase confirmation should display the following details:') do |table|
  expected = table.hashes.to_h { |row| [row.fetch('Field'), row.fetch('Value')] }
  record_action('PurchaseConfirmationDialog#matches_details?')
  expect(page_factory.purchase_confirmation_dialog.matches_details?(expected)).to be(true)
end

Then('the purchase confirmation should display a valid purchase ID and date') do
  record_action('PurchaseConfirmationDialog#valid_id_and_date?')
  expect(page_factory.purchase_confirmation_dialog.valid_id_and_date?).to be(true)
end

Then('the purchase confirmation dialog should be closed') do
  record_action('PurchaseConfirmationDialog#closed?')
  expect(page_factory.purchase_confirmation_dialog.closed?).to be(true)
end

Then('the checkout form total should match the recorded shopping cart total of {int}') do |expected_total|
  expect(@recorded_cart_total).to eq(expected_total)
  expect(@recorded_checkout_total).to eq(@recorded_cart_total)
end

Then('the purchase confirmation amount should match the recorded shopping cart total of {int} USD') do |expected_total|
  record_action("PurchaseConfirmationDialog#amount_usd(#{expected_total})")
  actual_amount = page_factory.purchase_confirmation_dialog.amount_usd
  expect(actual_amount).to eq(expected_total)
  expect(actual_amount).to eq(@recorded_cart_total)
end
