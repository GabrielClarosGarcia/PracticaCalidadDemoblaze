
# frozen_string_literal: true

module PaginationHelpers
  PRODUCT_SELECTOR = '#tbodyid .card-title'

  def pagination_catalog_names(expected_count)
    unless page.has_css?(
      PRODUCT_SELECTOR,
      count: expected_count,
      visible: true,
      wait: 15
    )
      actual_products = all(
        PRODUCT_SELECTOR,
        visible: true
      ).map { |element| element.text.strip }

      raise "Expected #{expected_count} products, " \
            "but found #{actual_products.size}: " \
            "#{actual_products.inspect}"
    end

    all(
      PRODUCT_SELECTOR,
      visible: true
    ).map { |element| element.text.strip }
  end

  def validate_pagination_products(expected, actual)
    return if expected.sort == actual.sort

    missing = expected - actual
    unexpected = actual - expected

    raise "Catalog products do not match.\n" \
          "Expected: #{expected.inspect}\n" \
          "Actual: #{actual.inspect}\n" \
          "Missing products: #{missing.inspect}\n" \
          "Unexpected products: #{unexpected.inspect}"
  end
end

World(PaginationHelpers)

Given('the first catalog page is displayed with the following products:') do |table|
  expected_products = table.hashes.map do |row|
    row.fetch('Product')
  end

  @first_page_products = pagination_catalog_names(
    expected_products.size
  )

  validate_pagination_products(
    expected_products,
    @first_page_products
  )

  puts "\nFirst catalog page:"
  puts @first_page_products
end

When('I select the next catalog page') do
  find('#next2', visible: true).click
end

Then('the second catalog page should display {int} distinct products not present on the first page') do |quantity|
  @second_page_products = pagination_catalog_names(quantity)

  unless @second_page_products.uniq.size == quantity
    raise 'Duplicate products were found on the second page'
  end

  repeated_products =
    @first_page_products & @second_page_products

  unless repeated_products.empty?
    raise "Products repeated across catalog pages: " \
          "#{repeated_products.inspect}"
  end

  puts "\nSecond catalog page:"
  puts @second_page_products

  puts "\nTotal distinct products: " \
       "#{(@first_page_products + @second_page_products).uniq.size}"
end

Given('I am viewing the second catalog page') do
  find('#next2', visible: true).click

  @second_page_products = pagination_catalog_names(6)

  repeated_products =
    @first_page_products & @second_page_products

  unless repeated_products.empty?
    raise "Unexpected repeated products: " \
          "#{repeated_products.inspect}"
  end
end

When('I return to the previous catalog page') do
  find('#prev2', visible: true).click
end

Then('the original catalog products should be displayed again') do
  restored_products = pagination_catalog_names(
    @first_page_products.size
  )

  puts "\nRestored catalog products:"
  puts restored_products

  validate_pagination_products(
    @first_page_products,
    restored_products
  )
end
