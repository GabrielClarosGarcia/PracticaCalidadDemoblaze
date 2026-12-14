# language: en

@F012 @login @functional
Feature: User login
  As a registered customer
  I want to log in to my account
  So that I can access the store as an authenticated user

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage

  Scenario: Display all login form fields
    When I select the "Log in" navigation option
    Then a dialog titled "Log in" should be displayed
    And the login form should display the username and password fields
    And the login button should be displayed

  Scenario Outline: Reject login when username or password is missing
    Given I am viewing the login form
    When I submit the login form with username "<username>" and password "<password>"
    Then the login alert should be "<alert>"

    Examples:
      | case              | username   | password      | alert                                  |
      | Both fields empty |            |               | Please fill out Username and Password. |
      | Missing username  |            | QA_Test_2026! | Please fill out Username and Password. |
      | Missing password  | gabriel.qa |               | Please fill out Username and Password. |

  Scenario: Reject login with an unregistered username
    Given I am viewing the login form
    When I submit the login form with username "qa.user.not.registered.2026" and password "QA_Test_2026!"
    Then the login alert should be "User does not exist."

  Scenario: Reject login with an incorrect password
    Given I am viewing the login form
    When I submit the login form with username "pruebaGrupo1" and password "Invalid_QA_Password_2026!"
    Then the login alert should be "Wrong password."

  @smoke
  Scenario: Log in successfully with valid credentials
    When I log in with username "pruebaGrupo1" and password "123456789"
    Then I should see my username in the navigation bar
