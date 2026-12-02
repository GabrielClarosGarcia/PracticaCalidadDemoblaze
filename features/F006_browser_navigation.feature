
# language: en

@F006 @navigation @functional
Feature: Browser navigation
  As a customer
  I want to navigate using the browser history
  So that I can return to previously visited pages

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage

  Scenario: Return to the homepage using the browser Back button
    Given I am viewing the shopping cart page
    When I navigate back using the browser
    Then the browser should display the path "/index.html"
    And the page title should be "STORE"
    And the product "Samsung galaxy s6" should be visible
    And the product "Sony vaio i5" should be visible

  Scenario: Return to the shopping cart using the browser Forward button
    Given I am viewing the homepage after returning from the shopping cart
    When I navigate forward using the browser
    Then the shopping cart page should be displayed
    And the following shopping cart sections should be displayed:
      | Section  |
      | Products |
      | Total    |

  Scenario Outline: Restore the previously visited product using browser history
    Given I have visited the product "<product>" priced at "<price>" and returned to the homepage
    When I navigate forward using the browser
    Then the previously visited product page should be restored
    And the product detail should display the name "<product>" and price "<price>"

    Examples:
      | product           | price |
      | Samsung galaxy s6 | $360  |
      | Nokia lumia 1520  | $820  |
      | Sony vaio i5      | $790  |
