Given('I have recorded the shopping cart total of {int}') do |expected_total|
  unless page.has_css?('#totalp', exact_text: expected_total.to_s, visible: true)
    actual_total = page.has_css?('#totalp', visible: :all) ? find('#totalp', visible: :all).text.strip : '(missing)'
    raise "Expected shopping cart total #{expected_total}, but found '#{actual_total}'"
  end

  @recorded_cart_total = find('#totalp', visible: true).text.strip.to_i
end

Given('I have submitted a valid purchase from the shopping cart') do
  step 'I am viewing the shopping cart page'
  step 'I open the checkout form'

  within('#orderModal.show') do
    fill_in 'name', with: 'Test Customer'
    fill_in 'country', with: 'Bolivia'
    fill_in 'city', with: 'Cochabamba'
    fill_in 'card', with: '4111111111111111'
    fill_in 'month', with: '12'
    fill_in 'year', with: '2028'
    find(:xpath, ".//button[normalize-space(.)='Purchase']", visible: true).click
  end

  unless page.has_css?('.sweet-alert.visible', visible: true)
    raise 'The purchase confirmation dialog did not appear'
  end

  unless page.has_xpath?("//div[contains(@class, 'sweet-alert') and contains(@class, 'visible')]//h2[normalize-space(.)='Thank you for your purchase!']", visible: true)
    raise 'The purchase confirmation title did not match'
  end
end

Given('I have completed and confirmed a purchase with valid checkout details') do
  step 'I have submitted a valid purchase from the shopping cart'
  step 'I confirm the purchase dialog'

  unless page.has_current_path?('/index.html', ignore_query: true)
    raise "Expected redirect to '/index.html' after confirming purchase, but got '#{page.current_url}'"
  end

  unless page.has_css?('#tbodyid .card', visible: true)
    raise 'The homepage catalog did not load after confirming purchase'
  end

  @selected_products = {}
end

When('I record the checkout form total') do
  unless page.has_xpath?("//div[@id='orderModal' and contains(@class, 'show')]//label[@id='totalm']", visible: true)
    raise 'The checkout modal total label is not visible'
  end

  total_text = find(:xpath, "//div[@id='orderModal' and contains(@class, 'show')]//label[@id='totalm']", visible: true).text.strip
  matched_number = total_text[/Total:\s*(\d+)/, 1]

  unless matched_number
    raise "Could not extract numeric checkout total from '#{total_text}'"
  end

  @recorded_checkout_total = matched_number.to_i
end

When('I confirm the purchase dialog') do
  unless page.has_css?('.sweet-alert.visible', visible: true)
    raise 'The purchase confirmation dialog is not visible'
  end

  ok_xpath = "//div[contains(@class, 'sweet-alert') and contains(@class, 'visible')]//button[contains(@class, 'confirm') and normalize-space(.)='OK']"

  unless page.has_xpath?(ok_xpath, visible: true)
    raise 'The OK button is not visible in the purchase confirmation dialog'
  end

  find(:xpath, ok_xpath, visible: true).click
end

Then('no purchase confirmation should be displayed') do
  unless page.has_no_css?('.sweet-alert.visible', visible: true)
    raise 'Unexpected purchase confirmation dialog is visible'
  end

  unless page.has_no_xpath?("//h2[normalize-space(.)='Thank you for your purchase!']", visible: true)
    raise 'Unexpected purchase confirmation heading is visible'
  end
end

Then('the purchase confirmation dialog should be displayed with title {string}') do |expected_title|
  unless page.has_css?('.sweet-alert.visible', visible: true)
    raise 'The purchase confirmation modal is not displayed'
  end

  unless page.has_xpath?("//div[contains(@class, 'sweet-alert') and contains(@class, 'visible')]//h2[normalize-space(.)='#{expected_title}']", visible: true)
    actual_title = find('.sweet-alert.visible h2', visible: true).text.strip
    raise "Expected confirmation title '#{expected_title}', but found '#{actual_title}'"
  end

  unless page.has_css?('.sweet-alert.visible p.lead', visible: true)
    raise 'The purchase confirmation details container is not visible'
  end
end

Then('the purchase confirmation should display the following details:') do |table|
  unless page.has_css?('.sweet-alert.visible p.lead', visible: true)
    raise 'The purchase confirmation details text is not visible'
  end

  confirmation_text = find('.sweet-alert.visible p.lead', visible: true).text

  table.hashes.each do |row|
    field = row.fetch('Field')
    expected_value = row.fetch('Value')
    expected_line = "#{field}: #{expected_value}"

    unless confirmation_text.lines.any? { |line| line.strip == expected_line }
      raise "Expected confirmation detail '#{expected_line}', but got:\n#{confirmation_text}"
    end
  end
end

Then('the purchase confirmation should display a valid purchase ID and date') do
  unless page.has_xpath?("//div[contains(@class, 'sweet-alert') and contains(@class, 'visible')]//p[contains(@class, 'lead')]", visible: true)
    raise 'The purchase confirmation details paragraph is not visible'
  end

  confirmation_text = find(:xpath, "//div[contains(@class, 'sweet-alert') and contains(@class, 'visible')]//p[contains(@class, 'lead')]", visible: true).text

  unless confirmation_text.match?(/^Id:\s*\d+\s*$/)
    raise "Valid purchase ID was not found in confirmation:\n#{confirmation_text}"
  end

  unless confirmation_text.match?(/^Date:\s*\d{1,2}\/\d{1,2}\/\d{4}\s*$/)
    raise "Valid purchase date was not found in confirmation:\n#{confirmation_text}"
  end
end

Then('the purchase confirmation dialog should be closed') do
  unless page.has_no_css?('.sweet-alert.visible', visible: true)
    raise 'Expected the purchase confirmation dialog to be closed, but it is still visible'
  end

  unless page.has_no_xpath?("//h2[normalize-space(.)='Thank you for your purchase!']", visible: true)
    raise 'Expected the purchase confirmation heading to disappear'
  end
end

Then('the checkout form total should match the recorded shopping cart total of {int}') do |expected_total|
  unless @recorded_cart_total == expected_total
    raise "Expected recorded cart total #{expected_total}, but had #{@recorded_cart_total.inspect}"
  end

  unless @recorded_checkout_total == @recorded_cart_total
    raise "Checkout form total (#{@recorded_checkout_total.inspect}) does not match cart total (#{@recorded_cart_total})"
  end
end

Then('the purchase confirmation amount should match the recorded shopping cart total of {int} USD') do |expected_total|
  unless page.has_css?('.sweet-alert.visible p.lead', visible: true)
    raise 'The purchase confirmation details are not visible'
  end

  confirmation_text = find('.sweet-alert.visible p.lead', visible: true).text
  matched_amount = confirmation_text[/^Amount:\s*(\d+)\s+USD\s*$/, 1]

  unless matched_amount
    raise "Could not find purchase amount in confirmation:\n#{confirmation_text}"
  end

  actual_amount = matched_amount.to_i

  unless actual_amount == expected_total && actual_amount == @recorded_cart_total
    raise "Confirmation amount (#{actual_amount} USD) does not match expected cart total (#{expected_total} USD)"
  end
end
