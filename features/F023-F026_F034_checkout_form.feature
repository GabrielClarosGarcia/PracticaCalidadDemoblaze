# language: en

@checkout
Feature: Checkout order form
  As a customer
  I want to open, inspect, validate, cancel, and reopen the Place Order form
  So that I can accurately enter and review my purchase details before submitting an order

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And the product catalog is displayed
    And I have added the product "Samsung galaxy s6" to the cart
    And I am viewing the shopping cart page

  @F023 @TC013 @smoke
  Scenario: Open the Place Order form from the shopping cart
    When I open the checkout form
    Then a dialog titled "Place order" should be displayed
    And the checkout form should display the total "Total: 360"

  @F024 @smoke @functional
  Scenario: Display all checkout form fields and controls
    When I open the checkout form
    Then a dialog titled "Place order" should be displayed
    And the checkout form should display the total "Total: 360"
    And the checkout form should display the following input fields:
      | Field       |
      | Name        |
      | Country     |
      | City        |
      | Credit card |
      | Month       |
      | Year        |
    And the checkout form should display the following controls:
      | Control             |
      | Close               |
      | Purchase            |
      | Header close button |

  @F025 @functional
  Scenario Outline: Reject checkout submission when mandatory fields are missing
    Given I have opened the checkout form
    When I submit the checkout form with name "<name>", country "<country>", city "<city>", credit card "<card>", month "<month>", and year "<year>"
    Then the checkout alert should be "Please fill out Name and Creditcard."
    And the checkout form should remain open
    And no purchase confirmation should be displayed

    Examples:
      | case                 | name          | country | city       | card             | month | year |
      | All fields empty     |               |         |            |                  |       |      |
      | Missing name         |               | Bolivia | Cochabamba | 4111111111111111 | 12    | 2028 |
      | Missing credit card  | Test Customer | Bolivia | Cochabamba |                  | 12    | 2028 |
      | Only optional fields |               | Bolivia | Cochabamba |                  | 12    | 2028 |

  @F026 @functional
  Scenario Outline: Cancel checkout without completing the purchase
    Given I have opened the checkout form
    When I close the checkout form using the "<control>"
    Then the checkout form should be closed
    And no purchase confirmation should be displayed
    And the shopping cart page should be displayed
    And the shopping cart should contain exactly 1 product
    And the shopping cart should display the following products:
      | Product           | Price |
      | Samsung galaxy s6 | 360   |
    And the shopping cart total should be 360

    Examples:
      | control             |
      | footer Close button |
      | header close button |

  @F034 @functional @observed_behavior
  Scenario: Retain previously entered field values when reopening the checkout form
    Given I have opened the checkout form
    And I have filled in the checkout form with:
      | Field       | Value            |
      | Name        | Test Customer    |
      | Country     | Bolivia          |
      | City        | Cochabamba       |
      | Credit card | 4111111111111111 |
      | Month       | 12               |
      | Year        | 2028             |
    When I close the checkout form using the "footer Close button"
    And I open the checkout form
    Then a dialog titled "Place order" should be displayed
    And the checkout form should display the total "Total: 360"
    And the checkout form fields should contain the following values:
      | Field       | Value            |
      | Name        | Test Customer    |
      | Country     | Bolivia          |
      | City        | Cochabamba       |
      | Credit card | 4111111111111111 |
      | Month       | 12               |
      | Year        | 2028             |
