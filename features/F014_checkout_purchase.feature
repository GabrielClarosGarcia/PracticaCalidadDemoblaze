
# language: en

@F014 @checkout @purchase @functional
Feature: Checkout and purchase
  As a guest customer
  I want to review my cart and complete a purchase
  So that I can place an order with accurate information

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage

  Scenario: Review the selected product and price before checkout
    Given I have a product in the cart for checkout
    When I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the checkout cart should contain only "Samsung galaxy s6" priced at 360 USD

  @smoke
  Scenario: Display all purchase form fields
    Given I have a product in the cart for checkout
    When I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    When I open the purchase form
    Then the purchase form should be displayed

  @smoke
  Scenario: Complete a purchase with valid customer information
    Given I have a product in the cart for checkout
    When I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the checkout cart should contain only "Samsung galaxy s6" priced at 360 USD
    When I open the purchase form
    Then the purchase form should be displayed
    When I complete the purchase with the following information
      | Name        | Test Customer    |
      | Country     | Bolivia          |
      | City        | Cochabamba       |
      | Credit card | 4111111111111111 |
      | Month       | 12               |
      | Year        | 2028             |
    Then I should see a purchase confirmation for "Test Customer" with a total of 360 USD
