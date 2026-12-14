# language: en

@F011 @signup @functional
Feature: User registration
  As a visitor
  I want to create a store account
  So that I can access the store as a registered user

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage

  Scenario: Display all sign-up form fields
    When I select the "Sign up" navigation option
    Then a dialog titled "Sign up" should be displayed
    And the sign-up form should display the username and password fields
    And the sign-up button should be displayed

  @smoke
  Scenario Outline: Require username and password to register
    Given I am viewing the sign-up form
    When I submit the sign-up form with username "<username>" and password "<password>"
    Then the sign-up alert should be "<alert>"
    And the sign-up form should remain open

    Examples:
      | case              | username   | password      | alert                                  |
      | Both fields empty |            |               | Please fill out Username and Password. |
      | Missing username  |            | QA_Test_2026! | Please fill out Username and Password. |
      | Missing password  | gabriel.qa |               | Please fill out Username and Password. |

  Scenario: Register a new user with valid credentials
    Given I am viewing the sign-up form
    When I submit the sign-up form with username "gabriel.qa" and password "QA_Test_2026!"
    Then the sign-up alert should be "Sign up successful."

  Scenario: Reject registration with an existing username
    Given a registered account exists with username "gabriel.duplicate" and password "QA_Test_2026!"
    When I submit the same sign-up credentials again
    Then the sign-up alert should be "This user already exist."
