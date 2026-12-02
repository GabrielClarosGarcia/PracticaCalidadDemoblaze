
# language: en

@F004 @catalog @functional
Feature: Catalog product cards
  As a customer
  I want to see product information in the catalog
  So that I can compare products before purchasing

  Background:
    Given I am using the store as a guest

  Scenario: Display the correct prices in the product catalog
    When I open the Demoblaze homepage
    Then the following catalog cards should display their prices:
      | Product           | Price |
      | Samsung galaxy s6 | $360  |
      | Sony vaio i5      | $790  |

  Scenario: Display complete information for every catalog product
    When I open the Demoblaze homepage
    Then all 9 catalog cards should have unique names, positive prices and descriptions
