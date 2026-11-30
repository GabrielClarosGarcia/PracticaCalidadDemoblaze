# language: en

Feature: Add a product to the shopping cart
  As a Demoblaze user
  I want to add a product to the shopping cart
  So that I can confirm it is properly listed with its name and price

  @smoke @TC007
  Scenario: Add a product to the cart and verify its presence
    Given I open the Demoblaze homepage
    And the product catalog is displayed
    When I select the product "Samsung galaxy s6" from the catalog
    And I add the product to the cart and accept the confirmation alert
    And I go to the shopping cart
    Then the cart should display the product "Samsung galaxy s6" with its name and price
