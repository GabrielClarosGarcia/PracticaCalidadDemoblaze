# language: en

@smoke @TC013
Feature: Demoblaze order form

  Scenario: Open the purchase form successfully
    Given I open the Demoblaze homepage
    And I have a product in the cart for checkout
    When I open the purchase form
    Then the purchase form should be displayed