Given('I have opened the checkout form') do
  step 'I open the checkout form'
end

Given('I have filled in the checkout form with:') do |table|
  unless page.has_css?('#orderModal.show', visible: true)
    raise 'The checkout modal is not open'
  end

  field_ids = {
    'Name' => 'name',
    'Country' => 'country',
    'City' => 'city',
    'Credit card' => 'card',
    'Month' => 'month',
    'Year' => 'year'
  }

  within('#orderModal.show') do
    table.hashes.each do |row|
      field_name = row.fetch('Field')
      field_id = field_ids.fetch(field_name)

      unless page.has_css?("##{field_id}", visible: true)
        raise "Checkout input '#{field_name}' is not visible"
      end

      fill_in field_id, with: row.fetch('Value')
    end
  end
end

When('I open the checkout form') do
  if @selected_products&.any?
    unless page.has_css?('#tbodyid tr', minimum: 1, visible: true)
      raise 'Cart products did not finish loading before opening checkout'
    end

    unless page.has_xpath?("//h3[@id='totalp' and normalize-space(.)!='']", visible: true)
      raise 'Cart total did not finish loading before opening checkout'
    end
  end

  unless page.has_xpath?("//button[normalize-space(.)='Place Order']", visible: true)
    raise 'The Place Order button is not visible'
  end

  find(:xpath, "//button[normalize-space(.)='Place Order']", visible: true).click

  unless page.has_css?('#orderModal.show', visible: true)
    raise 'The Place order modal did not open'
  end

  unless page.has_xpath?("//div[@id='orderModal' and contains(@class, 'show')]//h5[@id='orderModalLabel' and normalize-space(.)='Place order']", visible: true)
    raise 'The Place order modal title is not visible'
  end

  unless page.has_css?('#orderModal.show #name', visible: true)
    raise 'The Place order modal fields did not become visible'
  end

  sleep 0.5
end

When('I submit the checkout form with name {string}, country {string}, city {string}, credit card {string}, month {string}, and year {string}') do |name, country, city, card, month, year|
  unless page.has_xpath?("//div[@id='orderModal' and contains(@class, 'show')]", visible: true)
    raise 'The checkout modal is not visible'
  end

  within('#orderModal.show') do
    fill_in 'name', with: name
    fill_in 'country', with: country
    fill_in 'city', with: city
    fill_in 'card', with: card
    fill_in 'month', with: month
    fill_in 'year', with: year

    unless page.has_xpath?(".//button[normalize-space(.)='Purchase']", visible: true)
      raise 'The Purchase button is not visible in the checkout modal'
    end

    @checkout_alert = page.accept_alert do
      find(:xpath, ".//button[normalize-space(.)='Purchase']", visible: true).click
    end
  end
end

When('I complete the checkout form with the following details:') do |table|
  step 'I have filled in the checkout form with:', table

  within('#orderModal.show') do
    unless page.has_css?('.modal-footer button', exact_text: 'Purchase', visible: true)
      raise 'The Purchase button is not visible in the checkout modal'
    end

    find('.modal-footer button', exact_text: 'Purchase', visible: true).click
  end
end

When('I close the checkout form using the {string}') do |control|
  unless page.has_css?('#orderModal.show', visible: true)
    raise 'The checkout modal is not open'
  end

  case control
  when 'footer Close button'
    close_xpath = "//div[@id='orderModal' and contains(@class, 'show')]//div[contains(@class, 'modal-footer')]//button[normalize-space(.)='Close']"

    unless page.has_xpath?(close_xpath, visible: true)
      raise 'The footer Close button is not visible in the checkout modal'
    end

    find(:xpath, close_xpath, visible: true).click
  when 'header close button'
    close_css = '#orderModal.show .modal-header button.close'

    unless page.has_css?(close_css, visible: true)
      raise 'The header close button is not visible in the checkout modal'
    end

    find(close_css, visible: true).click
  else
    raise "Unsupported checkout close control: '#{control}'"
  end

  unless page.has_no_css?('#orderModal.show', visible: true) && page.has_no_css?('.modal-backdrop', visible: true)
    raise "The checkout modal did not close after clicking '#{control}'"
  end
end

Then('the checkout form should display the total {string}') do |expected_total|
  unless page.has_xpath?("//div[@id='orderModal' and contains(@class, 'show')]//label[@id='totalm' and normalize-space(.)='#{expected_total}']", visible: true)
    actual_total = page.has_css?('#totalm', visible: :all) ? find('#totalm', visible: :all).text.strip : '(missing)'
    raise "Expected checkout modal total '#{expected_total}', but found '#{actual_total}'"
  end
end

Then('the checkout form should display the total {string} without an amount') do |expected_label|
  unless page.has_css?('#orderModal.show #totalm', exact_text: expected_label, visible: true)
    actual_total = find('#totalm', visible: :all).text.strip
    raise "Expected checkout modal total label '#{expected_label}' without amount, but found '#{actual_total}'"
  end

  actual_text = find('#orderModal.show #totalm', visible: true).text.strip

  if actual_text.match?(/\d/)
    raise "Expected no numeric amount in checkout total, but found '#{actual_text}'"
  end
end

Then('the checkout form should display the following input fields:') do |table|
  unless page.has_css?('#orderModal.show', visible: true)
    raise 'The checkout modal is not visible'
  end

  field_map = {
    'Name' => ['Name:', 'name'],
    'Country' => ['Country:', 'country'],
    'City' => ['City:', 'city'],
    'Credit card' => ['Credit card:', 'card'],
    'Month' => ['Month:', 'month'],
    'Year' => ['Year:', 'year']
  }

  within('#orderModal.show') do
    table.hashes.each do |row|
      field_name = row.fetch('Field')
      label_text, input_id = field_map.fetch(field_name)

      unless page.has_xpath?(".//label[normalize-space(.)='#{label_text}']", visible: true)
        raise "Label '#{label_text}' is not visible in the checkout modal"
      end

      unless page.has_css?("input##{input_id}", visible: true)
        raise "Input field '#{field_name}' (##{input_id}) is not visible in the checkout modal"
      end
    end
  end
end

Then('the checkout form should display the following controls:') do |table|
  unless page.has_xpath?("//div[@id='orderModal' and contains(@class, 'show')]", visible: true)
    raise 'The checkout modal is not visible'
  end

  table.hashes.each do |row|
    control = row.fetch('Control')

    case control
    when 'Close'
      unless page.has_xpath?("//div[@id='orderModal' and contains(@class, 'show')]//div[contains(@class, 'modal-footer')]//button[normalize-space(.)='Close']", visible: true)
        raise 'The Close button is not visible in the checkout modal'
      end
    when 'Purchase'
      unless page.has_css?('#orderModal.show .modal-footer button', exact_text: 'Purchase', visible: true)
        raise 'The Purchase button is not visible in the checkout modal'
      end
    when 'Header close button'
      unless page.has_css?('#orderModal.show .modal-header button.close', visible: true)
        raise 'The header close button is not visible in the checkout modal'
      end
    else
      raise "Unsupported checkout control: '#{control}'"
    end
  end
end

Then('the checkout alert should be {string}') do |expected_alert|
  unless @checkout_alert == expected_alert
    raise "Expected checkout alert '#{expected_alert}', but received '#{@checkout_alert}'"
  end
end

Then('the checkout form should remain open') do
  unless page.has_css?('#orderModal.show', visible: true)
    raise 'Expected the checkout modal to remain open, but it is closed'
  end

  unless page.has_xpath?("//div[@id='orderModal' and contains(@class, 'show')]//h5[@id='orderModalLabel' and normalize-space(.)='Place order']", visible: true)
    raise 'Expected the Place order modal title to remain visible'
  end
end

Then('the checkout form should be closed') do
  unless page.has_no_css?('#orderModal.show', visible: true)
    raise 'Expected the checkout modal to be closed, but it is still visible'
  end

  unless page.has_no_css?('.modal-backdrop', visible: true)
    raise 'Expected the modal backdrop to be removed, but it is still visible'
  end

  unless page.has_no_xpath?("//body[contains(@class, 'modal-open')]")
    raise 'Expected body.modal-open class to be removed after closing the modal'
  end
end

Then('the checkout form fields should contain the following values:') do |table|
  unless page.has_css?('#orderModal.show', visible: true)
    raise 'The checkout modal is not visible'
  end

  field_ids = {
    'Name' => 'name',
    'Country' => 'country',
    'City' => 'city',
    'Credit card' => 'card',
    'Month' => 'month',
    'Year' => 'year'
  }

  within('#orderModal.show') do
    table.hashes.each do |row|
      field_name = row.fetch('Field')
      expected_value = row.fetch('Value')
      field_id = field_ids.fetch(field_name)

      unless page.has_xpath?(".//input[@id='#{field_id}']", visible: true)
        raise "Checkout input '#{field_name}' is not visible"
      end

      actual_value = find(:xpath, ".//input[@id='#{field_id}']", visible: true).value

      unless actual_value == expected_value
        raise "Expected '#{field_name}' value '#{expected_value}', but found '#{actual_value}'"
      end
    end
  end
end
