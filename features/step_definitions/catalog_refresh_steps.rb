
# frozen_string_literal: true

module CatalogRefreshHelpers
  REFRESH_CARD_SELECTOR = '#tbodyid .card'

  def capture_refresh_catalog(quantity)
    unless page.has_css?(
      REFRESH_CARD_SELECTOR,
      count: quantity,
      visible: true
    )
      raise "Expected #{quantity} visible catalog products"
    end

    products = all(
      REFRESH_CARD_SELECTOR,
      visible: true
    ).map do |card|
      {
        name: card.find('.card-title').text.strip,
        price: card.find('h5').text.strip
      }
    end

    names = products.map { |product| product[:name] }

    unless names.uniq.size == quantity
      raise "Duplicate product names detected: #{names.inspect}"
    end

    products.sort_by { |product| product[:name] }
  end
end

World(CatalogRefreshHelpers)

Given('I have recorded the {int} products and prices from the catalog') do |quantity|
  @refresh_product_quantity = quantity
  @recorded_refresh_catalog = capture_refresh_catalog(quantity)

  puts "\nOriginal catalog:"

  @recorded_refresh_catalog.each do |product|
    puts "#{product[:name]} | #{product[:price]}"
  end
end

When('I refresh the current page') do
  page.refresh
end

When('I refresh the current page {int} times') do |quantity|
  quantity.times do |index|
    page.refresh

    unless page.has_css?(
      '#tbodyid .card',
      count: @refresh_product_quantity,
      visible: true
    )
      raise "Catalog did not load after refresh #{index + 1}"
    end

    puts "Refresh #{index + 1}/#{quantity} completed"
  end
end

Then('the recorded catalog products and prices should remain unchanged') do
  unless @recorded_refresh_catalog
    raise 'No original catalog information was recorded'
  end

  current_catalog = capture_refresh_catalog(
    @refresh_product_quantity
  )

  puts "\nCatalog after refreshing:"

  current_catalog.each do |product|
    puts "#{product[:name]} | #{product[:price]}"
  end

  unless current_catalog == @recorded_refresh_catalog
    missing = @recorded_refresh_catalog - current_catalog
    unexpected = current_catalog - @recorded_refresh_catalog

    raise "Catalog information changed after refreshing.\n" \
          "Missing or modified products: #{missing.inspect}\n" \
          "Unexpected products: #{unexpected.inspect}"
  end

  puts 'Catalog names and prices remain unchanged'
end
