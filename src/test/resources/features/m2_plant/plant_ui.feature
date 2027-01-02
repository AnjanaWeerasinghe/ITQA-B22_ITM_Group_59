@M2 @UI
Feature: M2 Plant Management - Admin App pages

  Background:
    Given admin is logged in to the Admin App

  # BUG-005: Page 2 is empty in app v1.0 instead of showing the 11th plant.
  @M2-UI-01 @BUG-005
  Scenario: Plant list default view
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name         | category  | price | quantity |
      | Snake Plant  | Succulent | 12.50 | 10       |
      | Aloe Vera    | Succulent | 8.50  | 10       |
      | Bamboo Palm  | Succulent | 18.00 | 6        |
      | Boston Fern  | Succulent | 11.00 | 8        |
      | Calathea     | Succulent | 16.00 | 7        |
      | Fiddle Leaf  | Succulent | 25.00 | 5        |
      | Jade Plant   | Succulent | 15.50 | 12       |
      | Money Tree   | Succulent | 20.00 | 9        |
      | Peace Lily   | Succulent | 14.00 | 6        |
      | Rubber Plant | Succulent | 19.00 | 7        |
      | Spider Plant | Succulent | 9.50  | 15       |
    And I am on the Plant List page
    Then the plant list shows these plants in order:
      | Aloe Vera    |
      | Bamboo Palm  |
      | Boston Fern  |
      | Calathea     |
      | Fiddle Leaf  |
      | Jade Plant   |
      | Money Tree   |
      | Peace Lily   |
      | Rubber Plant |
      | Snake Plant  |
    And the plant "Aloe Vera" shows price "8.50"
    And the plant "Snake Plant" shows price "12.50"
    And every plant row shows name, category, two-decimal price, quantity, Edit and Delete
    And the plant list has an "Add Plant" button
    When I go to page 2
    Then the plant list shows these plants in order:
      | Spider Plant |
    And every plant row shows name, category, two-decimal price, quantity, Edit and Delete

  # BUG-007: App v1.0 shows the "Low" badge at quantity 5 instead of only below 5.
  @M2-UI-02 @BUG-007
  Scenario: Low stock badge thresholds
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name       | category  | price | quantity |
      | Peace Lily | Succulent | 14.00 | 0        |
      | Aloe Vera  | Succulent | 8.50  | 4        |
      | Fern       | Succulent | 10.00 | 5        |
    And I am on the Plant List page
    Then the plant "Peace Lily" shows a Low badge
    And the plant "Aloe Vera" shows a Low badge
    And the plant "Fern" does not show a Low badge

  # SRS v2.2 sections 6.4.1 and 2.4: option is "All Indoor" and applies immediately.
  @M2-UI-03
  Scenario: Filter plant list by a main category
    Given these categories exist:
      | name      | parent  |
      | Indoor    |         |
      | Outdoor   |         |
      | Succulent | Indoor  |
      | Palms     | Indoor  |
      | Roses     | Outdoor |
    And these plants exist:
      | name       | category  | price | quantity |
      | Aloe Vera  | Succulent | 8.50  | 5        |
      | Areca Palm | Palms     | 15.00 | 7        |
      | Red Rose   | Roses     | 10.00 | 6        |
    And I am on the Plant List page
    When I filter the plant list by category "All Indoor"
    Then the plant list shows these plants in order:
      | Aloe Vera  |
      | Areca Palm |

  @M2-UI-04
  Scenario: Search plants by partial name in different case
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Peace Lily  | Succulent | 14.00 | 6        |
      | Snake Plant | Succulent | 12.50 | 10       |
    And I am on the Plant List page
    When I search the plant list for "LILY"
    Then the plant list shows these plants in order:
      | Peace Lily |

  @M2-UI-05
  Scenario: Empty plant list message
    Given I am on the Plant List page
    When I search the plant list for "zzz"
    Then the plant list is empty and shows "No plants found"

  @M2-UI-06
  Scenario: Category dropdown on Add Plant lists only sub-categories
    Given these categories exist:
      | name      | parent  |
      | Indoor    |         |
      | Outdoor   |         |
      | Succulent | Indoor  |
      | Palms     | Indoor  |
      | Roses     | Outdoor |
    When I open the Add Plant page
    Then the Add Plant Category dropdown offers only:
      | Palms     |
      | Roses     |
      | Succulent |

  @M2-UI-07
  Scenario: Add a plant with valid data
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When I add a plant with:
      | name     | Jade Plant |
      | category | Succulent  |
      | price    | 15.5       |
      | quantity | 20         |
    Then I am on the page "/admin/plants"
    And the page shows the message "Plant created successfully"
    And the plant "Jade Plant" shows price "15.50" and quantity "20"

  @M2-UI-08
  Scenario: Add plant with all mandatory fields empty
    When I submit the Add Plant form with all fields empty
    Then the Add Plant form shows these errors in red:
      | name     | Plant name is required |
      | category | Category is required   |
      | price    | Price is required      |
      | quantity | Quantity is required   |
    And the number of plants is 0

  # BUG-004: App v1.0 saves the plant with price 0.00 instead of showing the error.
  @M2-UI-09 @BUG-004
  Scenario: Add plant with price 0
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When I add a plant with:
      | name     | Zero Plant |
      | category | Succulent  |
      | price    | 0          |
      | quantity | 5          |
    Then the plant price error is "Price must be greater than 0" in red
    And the number of plants is 0

  @M2-UI-10
  Scenario: Add plant with price 10000.01
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When I add a plant with:
      | name     | Rare Orchid |
      | category | Succulent   |
      | price    | 10000.01    |
      | quantity | 1           |
    Then the plant price error is "Price cannot exceed 10000.00" in red
    And the number of plants is 0

  @M2-UI-11
  Scenario: Add plant with non-numeric price
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When I add a plant with:
      | name     | Text Price |
      | category | Succulent  |
      | price    | abc        |
      | quantity | 5          |
    Then the plant price error is "Price must be a number" in red
    And the number of plants is 0

  @M2-UI-12
  Scenario: Add plant with negative quantity
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When I add a plant with:
      | name     | Minus Plant |
      | category | Succulent   |
      | price    | 10          |
      | quantity | -1          |
    Then the plant quantity error is "Quantity cannot be negative" in red
    And the number of plants is 0

  @M2-UI-13
  Scenario: Edit a plant's price
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When I edit plant 1 to change its price to "14"
    Then I am on the page "/admin/plants"
    And the page shows the message "Plant updated successfully"
    And the plant "Snake Plant" shows price "14.00"

  @M2-UI-14
  Scenario: Delete a plant that has sales records
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And the Admin sold 1 of "Snake Plant"
    And I am on the Plant List page
    When I click Delete on the plant "Snake Plant"
    And I confirm the dialog
    Then the page shows the message "Plant cannot be deleted because it has sales records."
    And the plant list shows these plants in order:
      | Snake Plant |

  @M2-UI-15
  Scenario: Delete a plant without sales after confirming
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name       | category  | price | quantity |
      | Jade Plant | Succulent | 15.50 | 20       |
    And I am on the Plant List page
    When I click Delete on the plant "Jade Plant"
    Then the plant delete confirmation dialog asks about "Jade Plant"
    When I confirm the dialog
    Then the page shows the message "Plant deleted successfully"
    And the number of plants is 0
