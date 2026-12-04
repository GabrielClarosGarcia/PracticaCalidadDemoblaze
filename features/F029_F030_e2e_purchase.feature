# language: en

@e2e @purchase
Feature: End-to-end product purchase flow
  As a customer
  I want to select products from the catalog, add them to the cart, verify the total at checkout, and complete my purchase
  So that I can validate the full buying journey from product selection to order confirmation

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And the product catalog is displayed

  @F029 @smoke
  Scenario: Complete an end-to-end purchase of a single product from catalog to confirmation
    When I select the product "Samsung galaxy s6" from the catalog
    And I add the selected product to the shopping cart
    And I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the shopping cart should contain exactly 1 product
    And the shopping cart should display the following products:
      | Product           | Price |
      | Samsung galaxy s6 | 360   |
    And the shopping cart total should be 360
    When I open the checkout form
    Then a dialog titled "Place order" should be displayed
    And the checkout form should display the total "Total: 360"
    When I complete the checkout form with the following details:
      | Field       | Value            |
      | Name        | Test Customer    |
      | Country     | Bolivia          |
      | City        | Cochabamba       |
      | Credit card | 4111111111111111 |
      | Month       | 12               |
      | Year        | 2028             |
    Then the purchase confirmation dialog should be displayed with title "Thank you for your purchase!"
    And the purchase confirmation should display the following details:
      | Field       | Value            |
      | Name        | Test Customer    |
      | Card Number | 4111111111111111 |
      | Amount      | 360 USD          |
    And the purchase confirmation should display a valid purchase ID and date
    When I confirm the purchase dialog
    Then the purchase confirmation dialog should be closed
    And the browser should display the path "/index.html"
    And the product catalog should be displayed

  @F030 @smoke
  Scenario: Complete an end-to-end purchase of multiple products and verify the total amount
    When I add the following products by category to the shopping cart:
      | Category | Product           |
      | Phones   | Samsung galaxy s6 |
      | Phones   | Nokia lumia 1520  |
      | Laptops  | Sony vaio i5      |
    And I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the shopping cart should contain exactly 3 products
    And the shopping cart should display the following products:
      | Product           | Price |
      | Samsung galaxy s6 | 360   |
      | Nokia lumia 1520  | 820   |
      | Sony vaio i5      | 790   |
    And the shopping cart total should be 1970
    And the shopping cart total should match the sum of all displayed product prices
    When I open the checkout form
    Then a dialog titled "Place order" should be displayed
    And the checkout form should display the total "Total: 1970"
    When I complete the checkout form with the following details:
      | Field       | Value            |
      | Name        | Test Customer    |
      | Country     | Bolivia          |
      | City        | Cochabamba       |
      | Credit card | 4111111111111111 |
      | Month       | 12               |
      | Year        | 2028             |
    Then the purchase confirmation dialog should be displayed with title "Thank you for your purchase!"
    And the purchase confirmation should display the following details:
      | Field       | Value            |
      | Name        | Test Customer    |
      | Card Number | 4111111111111111 |
      | Amount      | 1970 USD         |
    And the purchase confirmation should display a valid purchase ID and date
    When I confirm the purchase dialog
    Then the purchase confirmation dialog should be closed
    And the browser should display the path "/index.html"
    And the product catalog should be displayed
