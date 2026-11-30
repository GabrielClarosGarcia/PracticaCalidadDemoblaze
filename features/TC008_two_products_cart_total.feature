# language: en

Feature: Shopping cart total calculation
  As a Demoblaze user
  I want to add two different products to the cart
  So that I can verify the total amount matches the sum of their individual prices

  @smoke @TC008
  Scenario: Add two different products and verify the cart total
    Given I open the Demoblaze homepage
    And the product catalog is displayed
    When I select the product "Samsung galaxy s6" from the catalog
    And I add the product to the cart and accept the confirmation alert
    And I return to the main catalog
    And I select the product "Nokia lumia 1520" from the catalog
    And I add the product to the cart and accept the confirmation alert
    And I go to the shopping cart
    Then the cart should display the product "Samsung galaxy s6" with its name and price
    And the cart should display the product "Nokia lumia 1520" with its name and price
    And the cart total should match the sum of the individual prices
