
# frozen_string_literal: true

Then('the following catalog cards should display their prices:') do |table|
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
    actual_price = card.find('h5', visible: true).text.strip

    unless actual_price == expected_price
      raise "Incorrect price for '#{product_name}'. " \
            "Expected: #{expected_price}. " \
            "Actual: #{actual_price}"
    end

    puts "#{product_name}: #{actual_price}"
  end
end

Then('all {int} catalog cards should have unique names, positive prices and descriptions') do |quantity|
  unless page.has_css?(
    '#tbodyid .card',
    count: quantity,
    visible: true
  )
    raise "Expected #{quantity} visible catalog cards"
  end

  cards = all('#tbodyid .card', visible: true)
  product_names = []

  cards.each do |card|
    name = card.find('.card-title').text.strip
    price = card.find('h5').text.strip
    description = card.find('.card-text').text.strip

    if name.empty?
      raise 'A product card has no name'
    end

    unless price.match?(/\A\$\d+(?:\.\d{1,2})?\z/) &&
           price.delete('$').to_f.positive?
      raise "Invalid price for '#{name}': #{price}"
    end

    if description.empty?
      raise "Missing description for '#{name}'"
    end

    product_names << name

    puts "#{name} | #{price} | Description available"
  end

  unless product_names.uniq.size == quantity
    duplicates = product_names.group_by { |name| name }
                              .select { |_, names| names.size > 1 }
                              .keys

    raise "Duplicate product names: #{duplicates.inspect}"
  end

  puts "Successfully validated #{quantity} product cards"
end
