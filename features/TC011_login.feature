# language: en

@smoke @TC011
Feature: Demoblaze login

  Scenario: Login with valid credentials
    Given I open the Demoblaze homepage
    When I log in with a valid account
    Then I should see my username in the navigation bar