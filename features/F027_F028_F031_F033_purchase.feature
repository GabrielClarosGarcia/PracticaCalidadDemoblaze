# language: en

@purchase
Feature: Order purchase, confirmation, amount verification, and post-purchase cart state
  As a customer
  I want to complete a purchase with valid information, verify the confirmation and billed amount, and see my cart cleared afterward
  So that I can be confident my order was processed accurately

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And the product catalog is displayed

  @F027 @TC014 @smoke
  Scenario: Complete a purchase successfully with complete customer details
    Given I have added the product "Samsung galaxy s6" to the cart
    And I am viewing the shopping cart page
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
      | Amount      | 360 USD          |
    And the purchase confirmation should display a valid purchase ID and date

  @F027 @functional @observed_behavior
  Scenario: Complete a purchase using only the mandatory Name and Credit card fields
    Given I have added the product "Samsung galaxy s6" to the cart
    And I am viewing the shopping cart page
    And I have opened the checkout form
    When I complete the checkout form with the following details:
      | Field       | Value            |
      | Name        | Minimal Customer |
      | Country     |                  |
      | City        |                  |
      | Credit card | 5555444433332222 |
      | Month       |                  |
      | Year        |                  |
    Then the purchase confirmation dialog should be displayed with title "Thank you for your purchase!"
    And the purchase confirmation should display the following details:
      | Field       | Value            |
      | Name        | Minimal Customer |
      | Card Number | 5555444433332222 |
      | Amount      | 360 USD          |
    And the purchase confirmation should display a valid purchase ID and date

  @F028 @functional
  Scenario: Display complete order details in the purchase confirmation dialog
    Given I have added the product "Nokia lumia 1520" to the cart
    And I am viewing the shopping cart page
    And I have opened the checkout form
    When I complete the checkout form with the following details:
      | Field       | Value            |
      | Name        | Ana QA           |
      | Country     | Bolivia          |
      | City        | La Paz           |
      | Credit card | 4242424242424242 |
      | Month       | 06               |
      | Year        | 2029             |
    Then the purchase confirmation dialog should be displayed with title "Thank you for your purchase!"
    And the purchase confirmation should display the following details:
      | Field       | Value            |
      | Name        | Ana QA           |
      | Card Number | 4242424242424242 |
      | Amount      | 820 USD          |
    And the purchase confirmation should display a valid purchase ID and date
    And the "OK" button should be visible

  @F028 @functional
  Scenario: Return to the homepage after confirming the purchase dialog
    Given I have added the product "Nokia lumia 1520" to the cart
    And I have submitted a valid purchase from the shopping cart
    When I confirm the purchase dialog
    Then the purchase confirmation dialog should be closed
    And the browser should display the path "/index.html"
    And the product catalog should be displayed

  @F031 @functional
  Scenario: Verify consistent amount across cart, checkout form, and confirmation for a single product
    Given I have added the product "Samsung galaxy s6" to the cart
    And I am viewing the shopping cart page
    And I have recorded the shopping cart total of 360
    When I open the checkout form
    And I record the checkout form total
    And I complete the checkout form with the following details:
      | Field       | Value            |
      | Name        | Test Customer    |
      | Country     | Bolivia          |
      | City        | Cochabamba       |
      | Credit card | 4111111111111111 |
      | Month       | 12               |
      | Year        | 2028             |
    Then the checkout form total should match the recorded shopping cart total of 360
    And the purchase confirmation amount should match the recorded shopping cart total of 360 USD

  @F031 @functional
  Scenario: Verify consistent amount across cart, checkout form, and confirmation for multiple products
    Given I have added the following products to the shopping cart:
      | Product           |
      | Samsung galaxy s6 |
      | Nokia lumia 1520  |
      | Sony vaio i5      |
    And I am viewing the shopping cart page
    And I have recorded the shopping cart total of 1970
    When I open the checkout form
    And I record the checkout form total
    And I complete the checkout form with the following details:
      | Field       | Value            |
      | Name        | Test Customer    |
      | Country     | Bolivia          |
      | City        | Cochabamba       |
      | Credit card | 4111111111111111 |
      | Month       | 12               |
      | Year        | 2028             |
    Then the checkout form total should match the recorded shopping cart total of 1970
    And the purchase confirmation amount should match the recorded shopping cart total of 1970 USD

  @F033 @functional
  Scenario: Clear the shopping cart after completing a purchase
    Given I have added the following products to the shopping cart:
      | Product           |
      | Samsung galaxy s6 |
      | Nokia lumia 1520  |
    And I have completed and confirmed a purchase with valid checkout details
    When I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the shopping cart should contain 0 products
    And the product "Samsung galaxy s6" should not appear in the cart
    And the product "Nokia lumia 1520" should not appear in the cart
    And the shopping cart total should be empty

  @F033 @functional
  Scenario: Keep the shopping cart empty after refreshing post-purchase
    Given I have added the product "Samsung galaxy s6" to the cart
    And I have completed and confirmed a purchase with valid checkout details
    And I am viewing the shopping cart page
    When I refresh the current page
    Then the shopping cart page should be displayed
    And the shopping cart should contain 0 products
    And the shopping cart total should be empty
