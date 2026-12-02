
# language: en

@F008 @carousel @functional
Feature: Homepage carousel
  As a customer
  I want to navigate through the promotional carousel
  So that I can view the available promotional images

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage

  Scenario: Navigate to the next carousel slide
    Given I am viewing carousel slide 1 with automatic rotation paused
    When I select the next carousel slide
    Then carousel slide 2 should be active

  Scenario: Navigate to the previous carousel slide
    Given I am viewing carousel slide 3 with automatic rotation paused
    When I select the previous carousel slide
    Then carousel slide 2 should be active

  Scenario Outline: Navigate using carousel indicators
    Given I am viewing carousel slide 1 with automatic rotation paused
    When I select carousel indicator <indicator>
    Then carousel slide <expected_slide> should be active

    Examples:
      | indicator | expected_slide |
      | 2         | 2              |
      | 3         | 3              |

  Scenario: Rotate carousel slides automatically
    Given I have recorded the active carousel slide
    When I wait for the carousel to rotate automatically
    Then the carousel should have advanced to the next slide
