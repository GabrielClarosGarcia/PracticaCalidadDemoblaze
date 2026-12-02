
# language: en

@F007 @catalog @functional
Feature: Catalog refresh
  As a customer
  I want to refresh the product catalog
  So that I can continue browsing without losing product information

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And the product catalog should be displayed

  Scenario: Preserve catalog products after refreshing the homepage
    Given I have recorded the 9 products and prices from the catalog
    When I refresh the current page
    Then the browser should display the path "/index.html"
    And the recorded catalog products and prices should remain unchanged
    And the page title should be "STORE"

  Scenario Outline: Restore the general catalog after refreshing a category
    Given I am viewing the "<category>" category with <quantity> products
    When I refresh the current page
    Then the category should display exactly 9 products
    And the following catalog cards should display their prices:
      | Product           | Price |
      | Samsung galaxy s6 | $360  |
      | Nokia lumia 1520  | $820  |
      | Sony vaio i5      | $790  |
    And the following product categories should be displayed:
      | Category |
      | Phones   |
      | Laptops  |
      | Monitors |

    Examples:
      | category | quantity |
      | Phones   | 7        |
      | Laptops  | 6        |
      | Monitors | 2        |

  Scenario: Maintain catalog information after repeated page refreshes
    Given I have recorded the 9 products and prices from the catalog
    When I refresh the current page 3 times
    Then the recorded catalog products and prices should remain unchanged
    And the store name should be "PRODUCT STORE"
