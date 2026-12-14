# frozen_string_literal: true

Then('the following catalog cards should display their prices:') do |table|
  table.hashes.each do |row|
    product_name = row.fetch('Product')
    expected_price = row.fetch('Price')
    record_action("HomePage#product_price(#{product_name})")
    expect(page_factory.home_page.product_price(product_name)).to eq(expected_price)
  end
end

Then('all {int} catalog cards should have unique names, positive prices and descriptions') do |quantity|
  record_action("HomePage#catalog_cards(#{quantity})")
  cards = page_factory.home_page.catalog_cards(quantity)
  expect(page_factory.home_page.all_cards_complete?(cards, quantity)).to be(true)
end
