
Given('I open the Demoblaze homepage') do
  visit('/index.html')
end

Then('the page title should be {string}') do |expected_title|
  actual_title = page.title

  unless actual_title == expected_title
    raise "Expected title '#{expected_title}', but got '#{actual_title}'"
  end
end

Then('the main navigation should be displayed') do
  unless page.has_css?('#navbarExample', visible: true)
    raise 'The main navigation is not displayed'
  end
end

Then('the product catalog should be displayed') do
  unless page.has_css?('#tbodyid .card', visible: true)
    raise 'The product catalog is not displayed'
  end
end
