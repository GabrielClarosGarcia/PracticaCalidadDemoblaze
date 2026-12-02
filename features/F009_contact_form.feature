
# language: en

@F009 @contact @functional
Feature: Contact form
  As a visitor
  I want to send a message to the store
  So that I can communicate with the store team

  Background:
    Given I am using the store as a guest
    And I open the Demoblaze homepage
    And I select the "Contact" navigation option
    And a dialog titled "New message" should be displayed

  Scenario: Display all contact form fields
    Then the contact form should display all contact fields
    And the "Send message" button should be displayed in the contact form

  Scenario: Send a message with valid contact information
    When I fill in the contact form with:
      | Field   | Value                                              |
      | Email   | qa.automation@example.com                          |
      | Name    | QA Automation                                      |
      | Message | I would like to request information about a product. |
    And I send the contact message
    Then the contact form should display the alert "Thanks for the message!!"

  @observed_behavior
  Scenario Outline: Observe the response when contact information is incomplete
    When I fill in the contact form with email "<email>", name "<name>" and message "<message>"
    And I send the contact message
    Then the contact form should display the alert "Thanks for the message!!"

    Examples:
      | case             | email                     | name       | message              |
      | All fields empty |                           |            |                      |
      | Missing email    |                           | Gabriel QA | Test contact message |
      | Missing name     | qa.automation@example.com |            | Test contact message |
      | Missing message  | qa.automation@example.com | Gabriel QA |                      |

  Scenario: Close the contact form using the header close control
    When I close the contact form using the header control
    Then the contact form should be closed

  Scenario: Close the contact form using the footer Close button
    When I close the contact form using the footer control
    Then the contact form should be closed
