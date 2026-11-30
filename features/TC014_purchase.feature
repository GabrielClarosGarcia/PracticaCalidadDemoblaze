# language: en

@smoke @TC014
Feature: Demoblaze purchase

  Scenario: Complete a purchase successfully
    Given I open the Demoblaze homepage
    And I have a product in the cart for checkout
    Then the checkout cart should contain only "Samsung galaxy s6" priced at 360 USD
    When I open the purchase form
    And I complete the purchase with the following information
      | Name        | Test Customer    |
      | Country     | Bolivia          |
      | City        | Cochabamba       |
      | Credit card | 4111111111111111 |
      | Month       | 12               |
      | Year        | 2028             |
    Then I should see a purchase confirmation for "Test Customer" with a total of 360 USD
