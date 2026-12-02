Given('I have a product in the cart for checkout') do
  page.current_window.maximize

  click_link 'Samsung galaxy s6', exact: true

  accept_alert('Product added') do
    click_link 'Add to cart'
  end

  find('#cartur').click

  unless page.has_css?('#tbodyid tr', text: 'Samsung galaxy s6')
    raise 'The selected product is not in the cart'
  end
end

When('I open the purchase form') do
  click_button 'Place Order'
end

Then('the purchase form should be displayed') do
  unless page.has_css?('#orderModal', visible: true)
    raise 'The purchase form is not displayed'
  end

  within('#orderModal') do
    fields = %w[name country city card month year]

    fields.each do |field|
      unless page.has_field?(field, visible: true)
        raise "The field '#{field}' is not displayed"
      end
    end

    unless page.has_button?('Purchase')
      raise 'The Purchase button is not displayed'
    end
  end
end



Then('the checkout cart should contain only {string} priced at {int} USD') do |product, amount|
  unless page.has_css?('#tbodyid tr', count: 1)
    raise 'The cart should contain exactly one product'
  end

  within('#tbodyid') do
    unless page.has_css?('td', exact_text: product)
      raise "Expected product: #{product}"
    end

    unless page.has_css?('td:nth-child(3)', exact_text: amount.to_s)
      raise "Expected product price: #{amount} USD"
    end
  end

  unless page.has_css?('#totalp', exact_text: amount.to_s)
    raise "Expected cart total: #{amount} USD"
  end
end

When('I complete the purchase with the following information') do |table|
  data = table.rows_hash

  within('#orderModal') do
    fill_in 'name', with: data.fetch('Name')
    fill_in 'country', with: data.fetch('Country')
    fill_in 'city', with: data.fetch('City')
    fill_in 'card', with: data.fetch('Credit card')
    fill_in 'month', with: data.fetch('Month')
    fill_in 'year', with: data.fetch('Year')

    click_button 'Purchase'
  end
end

Then('I should see a purchase confirmation for {string} with a total of {int} USD') do |customer, amount|
  unless page.has_css?('h2', exact_text: 'Thank you for your purchase!')
    raise 'The purchase confirmation is not displayed'
  end

  unless page.has_text?("Name: #{customer}")
    raise "Expected customer: #{customer}"
  end

  unless page.has_text?(/Id:\s*\d+/)
    raise 'The purchase ID is not displayed'
  end

  unless page.has_text?(/Amount:\s*#{amount}\s+USD\b/)
    raise "Expected purchase amount: #{amount} USD"
  end

  click_button 'OK'
end

