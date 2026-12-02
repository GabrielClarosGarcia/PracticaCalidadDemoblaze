
# language: en

@F001 @TC001
Feature: Demoblaze homepage
  As a customer
  I want to access the Demoblaze homepage
  So that I can browse products and navigate the store

  @smoke
  Scenario: Load the homepage successfully
    Given I am using the store as a guest
    When I open the Demoblaze homepage
    Then the page title should be "STORE"
    And the store name should be "PRODUCT STORE"
    And the following navigation options should be displayed:
      | Option  |
      | Home    |
      | Contact |
      | About us|
      | Cart    |
      | Log in  |
      | Sign up |
    And the product catalog should be displayed

  @functional
  Scenario: Display the available product categories
    Given I am using the store as a guest
    When I open the Demoblaze homepage
    Then the following product categories should be displayed:
      | Category |
      | Phones   |
      | Laptops  |
      | Monitors |
