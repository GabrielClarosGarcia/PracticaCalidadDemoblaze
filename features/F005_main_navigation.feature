
# language: en

@F005 @navigation @functional
Feature: Main navigation
  As a customer
  I want to navigate through the main menu
  So that I can access different sections of the store

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage

  Scenario: Navigate to the shopping cart
    When I select the "Cart" navigation option
    Then the shopping cart page should be displayed
    And the following shopping cart sections should be displayed:
      | Section  |
      | Products |
      | Total    |

  Scenario Outline: Return to the homepage from the shopping cart
    Given I am viewing the shopping cart page
    When I return to the homepage using "<navigation>"
    Then the page title should be "STORE"
    And the product "Samsung galaxy s6" should be visible
    And the product "Sony vaio i5" should be visible

    Examples:
      | navigation    |
      | Home          |
      | PRODUCT STORE |

  Scenario Outline: Open a section through the navigation menu
    When I select the "<option>" navigation option
    Then a dialog titled "<title>" should be displayed

    Examples:
      | option   | title         |
      | Contact  | New message   |
      | About us | About us      |
      | Log in   | Log in        |
      | Sign up  | Sign up       |
