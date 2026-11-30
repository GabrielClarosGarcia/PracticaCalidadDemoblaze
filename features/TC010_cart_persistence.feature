# language: en

Feature: Shopping cart persistence
  As a Demoblaze user
  I want to check whether the cart retains products after reloading the page
  So that I can verify the store's actual persistence behavior

  @smoke @TC010
  Scenario: Verify product persistence in the cart after reloading the page
    Given I open the Demoblaze homepage
    And the product catalog is displayed
    When I select the product "Samsung galaxy s6" from the catalog
    And I add the product to the cart and accept the confirmation alert
    And I go to the shopping cart
    And I reload the browser page
    Then the product "Samsung galaxy s6" should remain in the cart with its name and price
