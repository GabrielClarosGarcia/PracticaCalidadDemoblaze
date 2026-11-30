# language: en

@smoke
Feature: Demoblaze Phones category

  Scenario: Display Phones category products
    Given I open the Demoblaze homepage
    When I select the "Phones" category
    Then the products of the selected category should be displayed
    And the product "Samsung galaxy s6" should be visible