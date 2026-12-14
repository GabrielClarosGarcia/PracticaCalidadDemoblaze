# language: en

@F014 @checkout @purchase @functional
Feature: Checkout and purchase
  As a guest customer
  I want to review my cart before checkout
  So that I can verify my selected item and price before placing an order

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage

  Scenario: Review the selected product and price before checkout
    Given I have a product in the cart for checkout
    When I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the checkout cart should contain only "Samsung galaxy s6" priced at 360 USD
