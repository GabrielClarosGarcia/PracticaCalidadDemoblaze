
# language: en

@smoke
Feature: Demoblaze homepage

  Scenario: Load homepage successfully
    Given I open the Demoblaze homepage
    Then the page title should be "STORE"
    And the main navigation should be displayed
    And the product catalog should be displayed
