
# language: en

@F002 @catalog
Feature: Product category filtering
  As a customer
  I want to filter products by category
  So that I can find products that match my interests

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And the product catalog should be displayed

  @smoke
  Scenario Outline: Display products from the selected category
    When I select the "<category>" category
    Then the category should display exactly <quantity> products
    And the following category product should be displayed:
      | Product   | Price   |
      | <product> | <price> |
    And the product "<excluded>" should not be displayed in the catalog

    Examples:
      | category | quantity | product           | price | excluded          |
      | Phones   | 7        | Samsung galaxy s6 | $360  | Sony vaio i5      |
      | Laptops  | 6        | Sony vaio i5      | $790  | Samsung galaxy s6 |
      | Monitors | 2        | Apple monitor 24  | $400  | Samsung galaxy s6 |

  @functional
  Scenario Outline: Switch between product categories
    Given I am viewing the "<initial_category>" category with <initial_quantity> products
    When I select the "<target_category>" category
    Then the category should display exactly <target_quantity> products
    And the product "<expected_product>" should be visible
    And the product "<excluded_product>" should not be displayed in the catalog

    Examples:
      | initial_category | initial_quantity | target_category | target_quantity | expected_product  | excluded_product  |
      | Phones           | 7                | Laptops         | 6               | Sony vaio i5      | Samsung galaxy s6 |
      | Laptops          | 6                | Monitors        | 2               | Apple monitor 24  | Sony vaio i5      |
      | Monitors         | 2                | Phones          | 7               | Samsung galaxy s6 | Apple monitor 24  |

  @functional
  Scenario: Restore the general product catalog
    Given I am viewing the "Monitors" category with 2 products
    When I return to the general catalog through Home
    Then the product "Samsung galaxy s6" should be visible
    And the product "Sony vaio i5" should be visible
