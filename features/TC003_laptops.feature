# language: en

@smoke
Feature: Demoblaze Laptops category

  @pause
  Scenario: Display Laptops category products
    Given I open the Demoblaze homepage
    When I select the "Laptops" category
    Then the products of the selected category should be displayed
    And the product "Sony vaio i5" should be visible