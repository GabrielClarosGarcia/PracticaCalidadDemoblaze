# language: en

Feature: Remove products from the shopping cart
  As a Demoblaze user
  I want to remove a product from the shopping cart
  So that I can verify it is removed from the list and the total amount updates accordingly

  @smoke @TC009
  Scenario: Remove a product from a cart with two products and verify the updated total
    Given I open the Demoblaze homepage
    And the product catalog is displayed
    And I have added the product "Samsung galaxy s6" to the cart
    And I have added the product "Nokia lumia 1520" to the cart
    And I go to the shopping cart
    When I remove the product "Samsung galaxy s6" from the cart
    Then the product "Samsung galaxy s6" should not appear in the cart
    And the cart should display the product "Nokia lumia 1520" with its name and price
    And the cart total should update to match the sum of the remaining products
