# frozen_string_literal: true

Given('I have added the product {string} to the cart') do |product_name|
  visit('/index.html') unless page.has_css?('#tbodyid .card', visible: true)
  step %(I select the product "#{product_name}" from the catalog)
  step %(I add the product to the cart and accept the confirmation alert)
  step %(I return to the main catalog)
end

When('I add the product to the cart and accept the confirmation alert') do
  alert_message = page.accept_alert do
    click_link('Add to cart')
  end

  unless alert_message.include?('Product added')
    raise "Unexpected alert when adding product: '#{alert_message}'"
  end

  @selected_products ||= {}
  @selected_products[@current_product_name] = @current_product_price if @current_product_name
end

When('I return to the main catalog') do
  click_link('PRODUCT STORE')
  unless page.has_css?('#tbodyid .card', visible: true)
    raise 'The main product catalog was not displayed again'
  end
end

When('I go to the shopping cart') do
  click_link('Cart')
  unless page.has_current_path?(/cart\.html/)
    raise "Could not navigate to the cart page (current path: #{page.current_path})"
  end

  page.has_css?('#tbodyid tr', visible: true) if @selected_products&.any?
end

When('I remove the product {string} from the cart') do |product_name|
  row = find('#tbodyid tr', text: product_name)
  within(row) do
    click_link('Delete')
  end
  @selected_products&.delete(product_name)
end

When('I reload the browser page') do
  page.refresh
  unless page.has_current_path?(/cart\.html/)
    raise "The cart page did not load properly after reloading (current path: #{page.current_path})"
  end
end

Then('the cart should display the product {string} with its name and price') do |product_name|
  unless page.has_css?('#tbodyid tr', text: product_name, visible: true)
    raise "Product '#{product_name}' does not appear in the cart"
  end

  row = find('#tbodyid tr', text: product_name)
  cells = row.all('td')
  cart_name = cells[1]&.text&.strip
  cart_price = cells[2]&.text&.strip.to_i

  unless cart_name == product_name
    raise "Expected product name '#{product_name}' in the cart, but found '#{cart_name}'"
  end

  expected_price = @selected_products&.[](product_name)
  if expected_price
    unless cart_price == expected_price
      raise "Expected price #{expected_price} for '#{product_name}', but found #{cart_price}"
    end
  elsif cart_price <= 0
    raise "Displayed price for '#{product_name}' is invalid: '#{cells[2]&.text}'"
  end
end

Then('the cart total should match the sum of the individual prices') do
  rows = all('#tbodyid tr', minimum: 1)
  expected_total = rows.sum { |row| row.all('td')[2].text.strip.to_i }

  unless page.has_css?('#totalp', exact_text: expected_total.to_s, visible: true)
    actual_total = page.has_css?('#totalp') ? find('#totalp').text.strip : '(empty)'
    raise "Expected cart total to be #{expected_total}, but the cart displayed '#{actual_total}'"
  end
end

Then('the product {string} should not appear in the cart') do |product_name|
  unless page.has_no_css?('#tbodyid tr', text: product_name)
    raise "Product '#{product_name}' still appears in the cart after removal"
  end
end

Then('the cart total should update to match the sum of the remaining products') do
  rows = all('#tbodyid tr', minimum: 1)
  expected_total = rows.sum { |row| row.all('td')[2].text.strip.to_i }

  unless page.has_css?('#totalp', exact_text: expected_total.to_s, visible: true)
    actual_total = page.has_css?('#totalp') ? find('#totalp').text.strip : '(empty)'
    raise "Expected updated cart total to be #{expected_total}, but the cart displayed '#{actual_total}'"
  end
end

Then('the product {string} should remain in the cart with its name and price') do |product_name|
  step %(the cart should display the product "#{product_name}" with its name and price)
end
