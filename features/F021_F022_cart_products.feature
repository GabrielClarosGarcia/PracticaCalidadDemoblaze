# language: en

@cart
Feature: Multiple and duplicate products in the shopping cart
  As a customer
  I want to add multiple different products or repeat the same product in my shopping cart
  So that I can verify how the cart lists items and calculates the total amount

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And the product catalog is displayed

  @F021 @TC008 @smoke
  Scenario: Add two different products and verify cart content and total
    When I add the following products from the catalog to the shopping cart:
      | Product           |
      | Samsung galaxy s6 |
      | Nokia lumia 1520  |
    And I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the shopping cart should contain exactly 2 products
    And the shopping cart should display the following products:
      | Product           | Price |
      | Samsung galaxy s6 | 360   |
      | Nokia lumia 1520  | 820   |
    And the shopping cart total should be 1180
    And the shopping cart total should match the sum of all displayed product prices

  @F021 @functional
  Scenario: Add three different products across categories and verify cart content and total
    When I add the following products by category to the shopping cart:
      | Category | Product           |
      | Phones   | Samsung galaxy s6 |
      | Laptops  | Sony vaio i5      |
      | Monitors | Apple monitor 24  |
    And I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the shopping cart should contain exactly 3 products
    And the shopping cart should display the following products:
      | Product           | Price |
      | Samsung galaxy s6 | 360   |
      | Sony vaio i5      | 790   |
      | Apple monitor 24  | 400   |
    And the shopping cart total should be 1550
    And the shopping cart total should match the sum of all displayed product prices

  @F022 @functional @observed_behavior
  Scenario: Add the same product twice and verify duplicate entries and total
    When I add the product "Samsung galaxy s6" to the shopping cart 2 times
    And I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the shopping cart should contain exactly 2 products
    And the shopping cart should display 2 separate entries for "Samsung galaxy s6" priced at 360 each
    And the shopping cart total should be 720

  @F022 @functional @observed_behavior
  Scenario: Remove one entry of a duplicated product and retain the remaining entry
    Given I have added the product "Samsung galaxy s6" to the shopping cart 2 times
    And I am viewing the shopping cart page
    When I remove one instance of "Samsung galaxy s6" from the shopping cart
    Then the shopping cart should contain exactly 1 product
    And the shopping cart should display 1 entry for "Samsung galaxy s6" priced at 360
    And the shopping cart total should be 360
