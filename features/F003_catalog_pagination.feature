
# language: en

@F003 @pagination @functional
Feature: Catalog pagination
  As a customer
  I want to navigate between catalog pages
  So that I can browse all available products

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And the first catalog page is displayed with the following products:
      | Product           |
      | Samsung galaxy s6 |
      | Nokia lumia 1520   |
      | Nexus 6           |
      | Samsung galaxy s7 |
      | Iphone 6 32gb     |
      | Sony xperia z5    |
      | HTC One M9        |
      | Sony vaio i5      |
      | Sony vaio i7      |

  Scenario: Navigate to the second catalog page
    When I select the next catalog page
    Then the second catalog page should display 6 distinct products not present on the first page
    And the product "Apple monitor 24" should be visible
    And the product "MacBook air" should be visible

  Scenario: Return to the first catalog page
    Given I am viewing the second catalog page
    When I return to the previous catalog page
    Then the original catalog products should be displayed again
