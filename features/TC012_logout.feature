# language: en

@smoke @TC012
Feature: Demoblaze logout

  Scenario: Logout successfully
    Given I open the Demoblaze homepage
    When I log in with a valid account
    Then I should see my username in the navigation bar
    When I log out
    Then I should be logged out