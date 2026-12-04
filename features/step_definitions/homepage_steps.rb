
# frozen_string_literal: true

Given('I am using the store as a guest') do
  Capybara.reset_sessions!
end

When('I open the Demoblaze homepage') do
  visit('/index.html')
  page.current_window.resize_to(1366, 900)
end

Then('the page title should be {string}') do |expected_title|
  unless page.has_title?(expected_title, exact: true)
    raise "Expected title '#{expected_title}', but got '#{page.title}'"
  end
end

Then('the store name should be {string}') do |expected_name|
  unless page.has_css?('#nava',
                       text: expected_name,
                       exact_text: true)
    raise "Store name '#{expected_name}' is not displayed"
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

Then('the following navigation options should be displayed:') do |table|
  within('#navbarExample') do
    table.hashes.each do |row|
      option = row.fetch('Option')

      expected_text = if option == 'Home'
                        /\AHome(?:\s*\(current\))?\z/
                      else
                        /\A#{Regexp.escape(option)}\z/
                      end

      unless page.has_css?('a.nav-link',
                           text: expected_text,
                           visible: true)
        raise "Navigation option '#{option}' is not displayed"
      end
    end
  end
end

Then('the following product categories should be displayed:') do |table|
  table.hashes.each do |row|
    category = row.fetch('Category')

    unless page.has_css?('#itemc',
                         text: category,
                         exact_text: true,
                         visible: true)
      raise "Category '#{category}' is not displayed"
    end
  end
end
