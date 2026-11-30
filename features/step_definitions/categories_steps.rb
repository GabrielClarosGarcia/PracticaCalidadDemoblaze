When('I select the {string} category') do |category|
  find('#itemc', text: category).click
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