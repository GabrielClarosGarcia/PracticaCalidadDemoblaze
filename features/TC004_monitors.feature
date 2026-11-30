# language: en

@smoke
Feature: Demoblaze Monitors category

  @pause
  Scenario: Display Monitors category products
    Given I open the Demoblaze homepage
    When I select the "Monitors" category
    Then the products of the selected category should be displayed
    And the product "Apple monitor 24" should be visible