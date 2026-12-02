# language: en

@smoke @TC015
Feature: Demoblaze signup validation

  Scenario: Attempt to register with empty credentials
    Given I open the Demoblaze homepage
    When I attempt to sign up with empty credentials
    Then I should see the alert "Please fill out Username and Password."
    And the signup form should remain open
