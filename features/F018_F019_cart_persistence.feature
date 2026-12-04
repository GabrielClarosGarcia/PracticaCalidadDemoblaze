# language: en

@cart
Feature: Shopping cart persistence
  As a customer
  I want my shopping cart to retain added products across navigation and page refreshes
  So that I do not lose my selected items before completing a purchase

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And the product catalog is displayed

  @F018 @functional
  Scenario Outline: Retain cart products after navigating back to the homepage
    Given I have added the product "Samsung galaxy s6" to the cart
    And I am viewing the shopping cart page
    When I return to the homepage using "<navigation>"
    And I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the shopping cart should contain exactly 1 product
    And the shopping cart should display the following products:
      | Product           | Price |
      | Samsung galaxy s6 | 360   |
    And the shopping cart total should be 360

    Examples:
      | navigation    |
      | Home          |
      | PRODUCT STORE |

  @F018 @functional
  Scenario: Retain cart products after browsing categories and another product page
    Given I have added the product "Samsung galaxy s6" to the cart
    And I have added the product "Nokia lumia 1520" to the cart
    When I select the "Laptops" category
    And I select the product "Sony vaio i5" from the catalog
    And I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the shopping cart should contain exactly 2 products
    And the shopping cart should display the following products:
      | Product           | Price |
      | Samsung galaxy s6 | 360   |
      | Nokia lumia 1520  | 820   |
    And the shopping cart total should be 1180

  @F019 @TC010 @smoke
  Scenario: Retain cart products after refreshing the shopping cart page
    Given I have added the product "Samsung galaxy s6" to the cart
    And I am viewing the shopping cart page
    When I refresh the current page
    Then the shopping cart page should be displayed
    And the shopping cart should contain exactly 1 product
    And the shopping cart should display the following products:
      | Product           | Price |
      | Samsung galaxy s6 | 360   |
    And the shopping cart total should be 360

  @F019 @functional
  Scenario: Retain multiple cart products after repeated page refreshes
    Given I have added the product "Samsung galaxy s6" to the cart
    And I have added the product "Sony vaio i5" to the cart
    And I am viewing the shopping cart page
    When I refresh the shopping cart page 2 times
    Then the shopping cart page should be displayed
    And the shopping cart should contain exactly 2 products
    And the shopping cart should display the following products:
      | Product           | Price |
      | Samsung galaxy s6 | 360   |
      | Sony vaio i5      | 790   |
    And the shopping cart total should be 1150
