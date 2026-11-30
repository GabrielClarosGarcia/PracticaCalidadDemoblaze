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