Given('the shopping cart contains {int} products') do |expected_count|
  unless page.has_xpath?("//table[contains(@class, 'table')]", visible: true)
    raise 'The shopping cart table is not displayed'
  end

  if expected_count.zero?
    unless page.has_no_css?('#tbodyid tr', visible: true)
      raise 'Expected the shopping cart to be empty, but products are displayed'
    end
  else
    unless page.has_xpath?("//tbody[@id='tbodyid']/tr", count: expected_count, visible: true)
      raise "Expected #{expected_count} products in the shopping cart"
    end
  end
end

Given('I have added the following products to the shopping cart:') do |table|
  table.hashes.each do |row|
    step %(I have added the product "#{row.fetch('Product')}" to the cart)
  end
end

Given('I have added the product {string} to the shopping cart {int} times') do |product_name, times|
  step %(I add the product "#{product_name}" to the shopping cart #{times} times)
end

When('I add the selected product to the shopping cart') do
  unless page.has_xpath?("//h2[@class='name']", visible: true)
    raise 'The product details heading is not displayed'
  end

  unless page.has_xpath?("//a[normalize-space(.)='Add to cart']", visible: true)
    raise 'The Add to cart button is not visible'
  end

  alert_message = page.accept_alert do
    find(:xpath, "//a[normalize-space(.)='Add to cart']", visible: true).click
  end

  unless alert_message.include?('Product added')
    raise "Expected confirmation alert 'Product added', but got '#{alert_message}'"
  end
end

When('I add the following products from the catalog to the shopping cart:') do |table|
  table.hashes.each do |row|
    product_name = row.fetch('Product')
    visit('/index.html') unless page.has_css?('#tbodyid .card', visible: true)
    step %(I select the product "#{product_name}" from the catalog)
    step 'I add the selected product to the shopping cart'
    find(:xpath, "//a[@id='nava']", visible: true).click

    unless page.has_css?('#tbodyid .card', visible: true)
      raise 'The product catalog did not reload after returning to the homepage'
    end
  end
end

When('I add the following products by category to the shopping cart:') do |table|
  table.hashes.each do |row|
    category = row.fetch('Category')
    product_name = row.fetch('Product')

    visit('/index.html') unless page.has_css?('#itemc', visible: true)

    find(:xpath, "//a[@id='itemc' and normalize-space(.)='#{category}']", visible: true).click

    unless page.has_xpath?("//div[@id='tbodyid']//a[normalize-space(.)='#{product_name}']", visible: true)
      raise "Product '#{product_name}' did not appear under category '#{category}'"
    end

    find(:xpath, "//div[@id='tbodyid']//a[normalize-space(.)='#{product_name}']", visible: true).click

    unless page.has_css?('h2.name', exact_text: product_name, visible: true)
      raise "Product details page for '#{product_name}' did not load"
    end

    step 'I add the selected product to the shopping cart'
    find('#nava', visible: true).click

    unless page.has_css?('#tbodyid .card', visible: true)
      raise 'The main product catalog did not reload'
    end
  end
end

When('I add the product {string} to the shopping cart {int} times') do |product_name, times|
  visit('/index.html') unless page.has_css?('#tbodyid .card', visible: true)
  step %(I select the product "#{product_name}" from the catalog)

  times.times do
    step 'I add the selected product to the shopping cart'
  end
end

When('I remove one instance of {string} from the shopping cart') do |product_name|
  row_xpath = "//tbody[@id='tbodyid']/tr[td[2][normalize-space(.)='#{product_name}']]"

  unless page.has_xpath?(row_xpath, minimum: 2, visible: true)
    raise "Expected at least 2 entries for '#{product_name}' in the shopping cart"
  end

  initial_count = all(:xpath, row_xpath, visible: true).size

  within(all(:xpath, row_xpath, visible: true).first) do
    unless page.has_xpath?(".//a[normalize-space(.)='Delete']", visible: true)
      raise "The Delete link is not visible for '#{product_name}'"
    end

    find(:xpath, ".//a[normalize-space(.)='Delete']", visible: true).click
  end

  unless page.has_xpath?(row_xpath, count: initial_count - 1, visible: true)
    raise "Expected #{initial_count - 1} entries for '#{product_name}' after deletion"
  end
end

When('I refresh the shopping cart page {int} times') do |times|
  times.times do |index|
    page.refresh

    unless page.has_current_path?('/cart.html', ignore_query: true)
      raise "Expected '/cart.html' after refresh #{index + 1}, but got '#{page.current_url}'"
    end

    unless page.has_css?('#tbodyid tr', minimum: 1, visible: true)
      raise "Cart items did not reload after refresh #{index + 1}"
    end
  end
end

Then('the shopping cart table should display the following columns:') do |table|
  unless page.has_css?('table.table thead tr', visible: true)
    raise 'The shopping cart table header is not displayed'
  end

  table.hashes.each do |row|
    column = row.fetch('Column')

    unless page.has_xpath?("//table[contains(@class, 'table')]//thead//th[normalize-space(.)='#{column}']", visible: true)
      raise "Shopping cart table column '#{column}' is not displayed"
    end
  end
end

Then('the shopping cart should contain exactly {int} product(s)') do |expected_count|
  unless page.has_xpath?("//tbody[@id='tbodyid']/tr", count: expected_count, visible: true)
    actual_count = all(:xpath, "//tbody[@id='tbodyid']/tr", visible: true).size
    raise "Expected exactly #{expected_count} product(s) in the cart, but found #{actual_count}"
  end
end

Then('the shopping cart should contain {int} products') do |expected_count|
  if expected_count.zero?
    unless page.has_no_xpath?("//tbody[@id='tbodyid']/tr", visible: true)
      actual_count = all(:xpath, "//tbody[@id='tbodyid']/tr", visible: true).size
      raise "Expected 0 products in the cart, but found #{actual_count}"
    end
  else
    unless page.has_css?('#tbodyid tr', count: expected_count, visible: true)
      actual_count = all('#tbodyid tr', visible: true).size
      raise "Expected #{expected_count} products in the cart, but found #{actual_count}"
    end
  end
end

Then('the shopping cart should display the following products:') do |table|
  expected_products = table.hashes.map do |row|
    {
      product: row.fetch('Product'),
      price: row.fetch('Price')
    }
  end

  unless page.has_css?('#tbodyid tr', count: expected_products.size, visible: true)
    actual_count = all('#tbodyid tr', visible: true).size
    raise "Expected #{expected_products.size} cart rows, but found #{actual_count}"
  end

  actual_products = all('#tbodyid tr', visible: true).map do |row|
    unless row.has_css?('td:nth-child(1) img', visible: true)
      raise 'A cart row is missing its product image'
    end

    unless row.has_xpath?(".//td[4]/a[normalize-space(.)='Delete']", visible: true)
      raise 'A cart row is missing its Delete action'
    end

    {
      product: row.find('td:nth-child(2)', visible: true).text.strip,
      price: row.find('td:nth-child(3)', visible: true).text.strip
    }
  end

  sorted_expected = expected_products.sort_by { |item| [item[:product], item[:price]] }
  sorted_actual = actual_products.sort_by { |item| [item[:product], item[:price]] }

  unless sorted_actual == sorted_expected
    raise "Expected cart products #{sorted_expected.inspect}, but found #{sorted_actual.inspect}"
  end
end

Then('the shopping cart should display {int} separate entries for {string} priced at {int} each') do |expected_count, product_name, expected_price|
  row_xpath = "//tbody[@id='tbodyid']/tr[td[2][normalize-space(.)='#{product_name}'] and td[3][normalize-space(.)='#{expected_price}']]"

  unless page.has_xpath?(row_xpath, count: expected_count, visible: true)
    actual_count = all(:xpath, row_xpath, visible: true).size
    raise "Expected #{expected_count} entries for '#{product_name}' at #{expected_price}, but found #{actual_count}"
  end
end

Then('the shopping cart should display {int} entry for {string} priced at {int}') do |expected_count, product_name, expected_price|
  row_xpath = "//tbody[@id='tbodyid']/tr[td[2][normalize-space(.)='#{product_name}'] and td[3][normalize-space(.)='#{expected_price}']]"

  unless page.has_xpath?(row_xpath, count: expected_count, visible: true)
    actual_count = all(:xpath, row_xpath, visible: true).size
    raise "Expected #{expected_count} entry for '#{product_name}' at #{expected_price}, but found #{actual_count}"
  end
end

Then('the shopping cart total should be {int}') do |expected_total|
  unless page.has_css?('#totalp', exact_text: expected_total.to_s, visible: true)
    actual_total = page.has_css?('#totalp', visible: :all) ? find('#totalp', visible: :all).text.strip : '(missing)'
    raise "Expected shopping cart total to be #{expected_total}, but got '#{actual_total}'"
  end
end

Then('the shopping cart total should be empty') do
  unless page.has_xpath?("//h3[@id='totalp' and normalize-space(.)='']", visible: :all)
    actual_total = find('#totalp', visible: :all).text.strip
    raise "Expected shopping cart total to be empty, but got '#{actual_total}'"
  end
end

Then('the shopping cart total should match the sum of all displayed product prices') do
  rows = all(:xpath, "//tbody[@id='tbodyid']/tr", minimum: 1, visible: true)
  expected_sum = rows.sum { |row| row.find(:xpath, './td[3]', visible: true).text.strip.to_i }

  unless page.has_css?('#totalp', exact_text: expected_sum.to_s, visible: true)
    actual_total = find('#totalp', visible: :all).text.strip
    raise "Expected cart total #{expected_sum}, but found '#{actual_total}'"
  end
end
