
# language: en

@F010 @about_us @functional
Feature: About Us video
  As a visitor
  I want to watch the store presentation video
  So that I can learn more about the store

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage

  Scenario: Open the About Us video from the navigation menu
    When I select the "About us" navigation option
    Then a dialog titled "About us" should be displayed
    And the About Us video modal should be displayed
    And the embedded video player should be displayed

  Scenario: Load the embedded About Us video
    Given I am viewing the About Us video modal
    Then the embedded video should have a valid media source
    And the video metadata should be loaded

  Scenario: Play and pause the About Us video
    Given I am viewing the About Us video modal
    When I start the About Us video
    Then the video should be playing
    When I pause the About Us video
    Then the video should be paused

  Scenario: Stop video playback when closing the About Us modal
    Given I am viewing the About Us video modal
    When I start the About Us video
    And I close the About Us video modal
    Then the About Us video modal should be closed
    And video playback should be stopped
