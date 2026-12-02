
# frozen_string_literal: true

When('I select the {string} category') do |category|
  find('#itemc',
       text: category,
       exact_text: true,
       visible: true).click
end

Then('the products of the selected category should be displayed') do
  unless page.has_css?('#tbodyid .card', visible: true)
    raise 'The selected category has no visible products'
  end
end

Then('the product {string} should be visible') do |product_name|
  unless page.has_css?(
    '#tbodyid .card-title',
    text: product_name,
    visible: true
  )
    raise "Product '#{product_name}' was not found"
  end
end

Then('the category should display exactly {int} products') do |quantity|
  unless page.has_css?(
    '#tbodyid .card',
    count: quantity,
    visible: true
  )
    actual_quantity = all(
      '#tbodyid .card',
      visible: true
    ).size

    raise "Expected #{quantity} products, but found #{actual_quantity}"
  end
end

Then('the following category product should be displayed:') do |table|
  table.hashes.each do |row|
    product_name = row.fetch('Product')
    expected_price = row.fetch('Price')

    title = find(
      '#tbodyid .card-title',
      text: product_name,
      exact_text: true,
      visible: true
    )

    card = title.ancestor('.card')

    unless card.has_css?(
      'h5',
      text: expected_price,
      exact_text: true,
      visible: true
    )
      actual_price = card.find('h5').text

      raise "Expected price #{expected_price} for " \
            "'#{product_name}', but got #{actual_price}"
    end
  end
end

Then('the product {string} should not be displayed in the catalog') do |product_name|
  unless page.has_no_css?(
    '#tbodyid .card-title',
    text: product_name,
    exact_text: true,
    visible: true
  )
    raise "Unexpected product '#{product_name}' is displayed"
  end
end

Given('I am viewing the {string} category with {int} products') do |category, quantity|
  step "I select the \"#{category}\" category"
  step "the category should display exactly #{quantity} products"
end

When('I return to the general catalog through Home') do
  within('#navbarExample') do
    find(
      'a.nav-link',
      text: /\AHome(?:\s*\(current\))?\z/,
      visible: true
    ).click
  end
end
