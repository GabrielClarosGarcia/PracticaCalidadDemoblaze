# language: en

@smoke @TC014
Feature: Demoblaze purchase

  Scenario: Complete a purchase successfully
    Given I open the Demoblaze homepage
    And I have a product in the cart for checkout
    When I open the purchase form
    And I complete the purchase with valid information
    Then I should see the purchase confirmation