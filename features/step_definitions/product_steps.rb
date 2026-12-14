# frozen_string_literal: true

Given('the product catalog is displayed') do
  record_action('HomePage#catalog_visible?')
  expect(page_factory.home_page.catalog_visible?).to be(true)
end

When('I select the product {string} from the catalog') do |product_name|
  record_action("HomePage#open_product(#{product_name})")
  page_factory.home_page.open_product(product_name)
  expect(page_factory.product_page.loaded_for?(product_name)).to be(true)
  @current_product_name = product_name
  @current_product_price = page_factory.product_page.price_amount
end

Then('I should see the product details view for {string}') do |product_name|
  record_action("ProductPage#loaded_for?(#{product_name})")
  expect(page_factory.product_page.loaded_for?(product_name)).to be(true)
end

Then('the product details should display its name, price, and description') do
  record_action('ProductPage#complete_details?')
  expect(page_factory.product_page.complete_details?).to be(true)
end

Then('the {string} button should be visible') do |button_text|
  record_action("BasePage#action_visible?(#{button_text})")
  expect(page_factory.base_page.action_visible?(button_text)).to be(true)
end
