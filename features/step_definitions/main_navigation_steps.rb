
# frozen_string_literal: true

When('I select the {string} navigation option') do |option|
  expected_text = if option == 'Home'
                    /\AHome(?:\s*\(current\))?\z/
                  else
                    /\A#{Regexp.escape(option)}\z/
                  end

  within('#navbarExample') do
    find(
      'a.nav-link',
      text: expected_text,
      visible: true
    ).click
  end
end

Then('the shopping cart page should be displayed') do
  unless page.has_current_path?(
    '/cart.html',
    ignore_query: true
  )
    raise "Expected shopping cart page, but found #{page.current_url}"
  end

  unless page.has_css?(
    'button',
    text: 'Place Order',
    exact_text: true,
    visible: true
  )
    raise 'The Place Order button is not displayed'
  end

  puts "Shopping cart URL: #{page.current_url}"
end

Then('the following shopping cart sections should be displayed:') do |table|
  table.hashes.each do |row|
    section = row.fetch('Section')

    unless page.has_css?(
      'h2',
      text: section,
      exact_text: true,
      visible: true
    )
      raise "Shopping cart section '#{section}' is not displayed"
    end

    puts "Section verified: #{section}"
  end
end

Given('I am viewing the shopping cart page') do
  step 'I select the "Cart" navigation option'
  step 'the shopping cart page should be displayed'
end

When('I return to the homepage using {string}') do |navigation|
  case navigation
  when 'Home'
    step 'I select the "Home" navigation option'
  when 'PRODUCT STORE'
    find('#nava', visible: true).click
  else
    raise "Unknown navigation option: #{navigation}"
  end

  unless page.has_current_path?(
    '/index.html',
    ignore_query: true
  )
    raise "Expected homepage, but found #{page.current_url}"
  end
end

Then('a dialog titled {string} should be displayed') do |expected_title|
  unless page.has_css?(
    '.modal.show .modal-title',
    text: expected_title,
    exact_text: true,
    visible: true
  )
    raise "Dialog '#{expected_title}' is not displayed"
  end

  puts "Dialog verified: #{expected_title}"
end
