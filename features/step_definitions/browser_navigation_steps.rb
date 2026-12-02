
# frozen_string_literal: true

When('I navigate back using the browser') do
  page.go_back
end

When('I navigate forward using the browser') do
  page.go_forward
end

Then('the browser should display the path {string}') do |expected_path|
  unless page.has_current_path?(
    expected_path,
    ignore_query: true
  )
    raise "Expected path '#{expected_path}', " \
          "but found '#{page.current_url}'"
  end

  puts "Browser path verified: #{page.current_url}"
end

Given('I am viewing the homepage after returning from the shopping cart') do
  step 'I am viewing the shopping cart page'
  step 'I navigate back using the browser'
  step 'the browser should display the path "/index.html"'
  step 'the product "Samsung galaxy s6" should be visible'
end

Then('the product detail should display the name {string} and price {string}') do |product_name, expected_price|
  unless page.has_css?(
    '#tbodyid .name',
    text: product_name,
    exact_text: true,
    visible: true
  )
    raise "Product name '#{product_name}' is not displayed"
  end

  price_pattern = /\A#{Regexp.escape(expected_price)}(?:\s*\*\s*includes tax)?\z/i

  unless page.has_css?(
    '#tbodyid .price-container',
    text: price_pattern,
    visible: true
  )
    actual_price = find('#tbodyid .price-container').text

    raise "Expected price '#{expected_price}', " \
          "but found '#{actual_price}'"
  end

  puts "Product verified: #{product_name} | #{expected_price}"
end

Given('I have visited the product {string} priced at {string} and returned to the homepage') do |product_name, expected_price|
  find(
    '#tbodyid .card-title a',
    text: product_name,
    exact_text: true,
    visible: true
  ).click

  step 'the browser should display the path "/prod.html"'

  step "the product detail should display the name " \
       "\"#{product_name}\" and price \"#{expected_price}\""

  @previous_product_url = page.current_url

  page.go_back

  step 'the browser should display the path "/index.html"'
  step "the product \"#{product_name}\" should be visible"
end

Then('the previously visited product page should be restored') do
  unless @previous_product_url
    raise 'No previous product URL was recorded'
  end

  unless page.has_current_path?(
    @previous_product_url,
    url: true
  )
    raise "Expected product URL '#{@previous_product_url}', " \
          "but found '#{page.current_url}'"
  end

  puts "Product URL restored: #{page.current_url}"
end
