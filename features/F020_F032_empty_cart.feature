# language: en

@cart
Feature: Empty shopping cart behavior
  As a customer
  I want to see a clear empty shopping cart state and verify how checkout behaves without items
  So that I can confirm the store presentation and checkout rules for an empty cart

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage

  @F020 @functional
  Scenario: Display the empty shopping cart structure and controls
    When I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the following shopping cart sections should be displayed:
      | Section  |
      | Products |
      | Total    |
    And the shopping cart table should display the following columns:
      | Column |
      | Pic    |
      | Title  |
      | Price  |
      | x      |
    And the shopping cart should contain 0 products
    And the shopping cart total should be empty
    And the "Place Order" button should be visible

  @F020 @functional
  Scenario: Display an empty shopping cart after removing the only added product
    Given the product catalog is displayed
    And I have added the product "Samsung galaxy s6" to the cart
    And I am viewing the shopping cart page
    When I remove the product "Samsung galaxy s6" from the cart
    Then the shopping cart should contain 0 products
    And the product "Samsung galaxy s6" should not appear in the cart
    And the shopping cart total should be empty

  @F032 @functional @observed_behavior
  Scenario: Open the checkout form when the shopping cart is empty
    Given I am viewing the shopping cart page
    And the shopping cart contains 0 products
    When I open the checkout form
    Then a dialog titled "Place order" should be displayed
    And the checkout form should display the total "Total:" without an amount

  @F032 @functional
  Scenario: Require mandatory checkout fields even when the shopping cart is empty
    Given I am viewing the shopping cart page
    And the shopping cart contains 0 products
    And I have opened the checkout form
    When I submit the checkout form with name "", country "", city "", credit card "", month "", and year ""
    Then the checkout alert should be "Please fill out Name and Creditcard."
    And the checkout form should remain open
    And no purchase confirmation should be displayed

  @F032 @functional @observed_behavior
  Scenario: Observe that checkout completes with 0 USD when the shopping cart is empty
    Given I am viewing the shopping cart page
    And the shopping cart contains 0 products
    And I have opened the checkout form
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
      | Amount      | 0 USD            |
    And the purchase confirmation should display a valid purchase ID and date
