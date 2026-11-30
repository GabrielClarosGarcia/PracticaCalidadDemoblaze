# language: en

@smoke @TC015
Feature: Demoblaze signup validation

  Scenario: Attempt to register with empty credentials
    Given I open the Demoblaze homepage
    When I attempt to sign up with empty credentials
    Then I should see the required credentials alert