# language: en

@F013 @logout @functional
Feature: User logout
  As an authenticated customer
  I want to log out of my account
  So that I can securely end my session

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And I log in with username "pruebaGrupo1" and password "123456789"
    And I should see my username in the navigation bar

  @smoke
  Scenario: Log out successfully after authentication
    When I log out
    Then I should be logged out

  Scenario: Remain logged out after refreshing the homepage
    When I log out
    And I refresh the current page
    Then I should be logged out
    And the page title should be "STORE"
