# language: en

Feature: Product details view
  As a Demoblaze user
  I want to view the details of a product from the catalog
  So that I can see its name, price, description, and add-to-cart availability

  @smoke @TC006
  Scenario: View complete product details
    Given I open the Demoblaze homepage
    And the product catalog is displayed
    When I select the product "Samsung galaxy s6" from the catalog
    Then I should see the product details view for "Samsung galaxy s6"
    And the product details should display its name, price, and description
    And the "Add to cart" button should be visible
