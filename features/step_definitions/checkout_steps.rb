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




When('I complete the purchase with valid information') do
  within('#orderModal') do
    fill_in 'name', with: 'Test Customer'
    fill_in 'country', with: 'Bolivia'
    fill_in 'city', with: 'Cochabamba'
    fill_in 'card', with: '4111111111111111'
    fill_in 'month', with: '12'
    fill_in 'year', with: '2028'

    click_button 'Purchase'
  end
end

Then('I should see the purchase confirmation') do
  unless page.has_css?('h2', exact_text: 'Thank you for your purchase!')
    raise 'The purchase confirmation is not displayed'
  end

  unless page.has_text?('Name: Test Customer')
    raise 'The customer name is incorrect'
  end

  unless page.has_text?(/Id:\s*\d+/)
    raise 'The purchase ID is not displayed'
  end

  click_button 'OK'
end