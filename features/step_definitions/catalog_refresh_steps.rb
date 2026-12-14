# frozen_string_literal: true

Given('I have recorded the {int} products and prices from the catalog') do |quantity|
  record_action("HomePage#catalog_snapshot(#{quantity})")
  @refresh_product_quantity = quantity
  @recorded_refresh_catalog = page_factory.home_page.catalog_snapshot(quantity)
  expect(@recorded_refresh_catalog.map { |item| item[:name] }.uniq.size).to eq(quantity)
end

When('I refresh the current page') do
  record_action('BasePage#refresh_page')
  page_factory.base_page.refresh_page
end

When('I refresh the current page {int} times') do |quantity|
  record_action("BasePage#refresh_page x#{quantity}")
  quantity.times do
    page_factory.base_page.refresh_page
    expect(page_factory.home_page.product_count?(@refresh_product_quantity)).to be(true)
  end
end

Then('the recorded catalog products and prices should remain unchanged') do
  record_action("HomePage#catalog_snapshot(#{@refresh_product_quantity})")
  expect(@recorded_refresh_catalog).not_to be_nil
  current_catalog = page_factory.home_page.catalog_snapshot(@refresh_product_quantity)
  expect(current_catalog).to eq(@recorded_refresh_catalog)
end
