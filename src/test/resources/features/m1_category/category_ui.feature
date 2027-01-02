@M1 @UI
Feature: M1 Category Management - Admin App pages

  Background:
    Given admin is logged in to the Admin App

  @M1-UI-01
  Scenario: Category list default view
    Given these categories exist:
      | name     | parent |
      | Indoor   |        |
      | Outdoor  |        |
      | Cactus   |        |
      | Herbs    |        |
      | Climbers |        |
      | Ferns    |        |
      | Bonsai   |        |
      | Orchids  |        |
      | Aquatic  |        |
      | Shrubs   |        |
      | Grasses  |        |
      | Mosses   |        |
    And I am on the Category List page
    Then the category list shows IDs 1 to 10 in order
    And the category list has an "Add Category" button
    And every category row has an Edit and a Delete button
    When I go to page 2
    Then the category list shows IDs 11 to 12 in order
    And every category row has an Edit and a Delete button

  @M1-UI-02
  Scenario: Search categories by partial name in different case
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And I am on the Category List page
    When I search the categories for "IND"
    Then the category list shows exactly:
      | name   | parent |
      | Indoor |        |

  # SRS v2.2, section 2.4: the filter applies as soon as an option is chosen.
  @M1-UI-03
  Scenario: Filter categories by parent category
    Given these categories exist:
      | name      | parent  |
      | Indoor    |         |
      | Outdoor   |         |
      | Succulent | Indoor  |
      | Palms     | Indoor  |
      | Roses     | Outdoor |
    And I am on the Category List page
    When I filter the categories by parent "Indoor"
    Then the category list shows exactly:
      | name      | parent |
      | Succulent | Indoor |
      | Palms     | Indoor |

  @M1-UI-04
  Scenario: Sort categories by Parent ascending and descending
    Given these categories exist:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Roses   | Outdoor |
      | Palms   | Indoor  |
    And I am on the Category List page
    When I click the "Parent" header of the category list
    Then the category list shows exactly:
      | name    | parent  |
      | Indoor  |         |
      | Outdoor |         |
      | Palms   | Indoor  |
      | Roses   | Outdoor |
    And the category list is sorted by "Parent" ascending
    When I click the "Parent" header of the category list
    Then the category list shows exactly:
      | name    | parent  |
      | Roses   | Outdoor |
      | Palms   | Indoor  |
      | Indoor  |         |
      | Outdoor |         |
    And the category list is sorted by "Parent" descending

  @M1-UI-05
  Scenario: Empty category list message for a search with no match
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
    And I am on the Category List page
    When I search the categories for "xyz"
    Then the category list is empty and shows "No category found"

  @M1-UI-06
  Scenario: Add a main category with a valid name
    When I add a category named "Cactus"
    Then I am on the page "/admin/categories"
    And the page shows the message "Category created successfully"
    And the category list shows exactly:
      | name   | parent |
      | Cactus |        |

  @M1-UI-07
  Scenario: Add category with empty name
    When I add a category named ""
    Then the category name error is "Category name is required" in red
    And the number of categories is 0

  @M1-UI-08
  Scenario: Add category with a 2-character name (below minimum)
    When I add a category named "ab"
    Then the category name error is "Category name must be between 3 and 10 characters" in red
    And the number of categories is 0

  @M1-UI-09
  Scenario: Add category name with leading and trailing spaces
    When I add a category named "  Herbs  "
    Then the page shows the message "Category created successfully"
    And the category list shows exactly:
      | name  | parent |
      | Herbs |        |

  @M1-UI-10
  Scenario: Add duplicate category name under the same parent in different case
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Palms  | Indoor |
    When I add a category named "PALMS" under "Indoor"
    Then the category name error is "Category name already exists" in red
    And the number of categories is 2

  # Our test case gives Cactus the ID 5, so a fourth category (Palms) is created before it.
  @M1-UI-11
  Scenario: Parent Category dropdown on the Edit page
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
      | Palms     | Indoor |
      | Cactus    |        |
    When I open the Edit page of category 2
    Then the Parent Category dropdown offers only:
      | None (main category) |
      | Cactus               |
      | Indoor               |

  @M1-UI-12
  Scenario: Delete an unused category after confirming
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
      | Cactus |        |
    And I am on the Category List page
    When I click Delete on the category "Cactus"
    Then the dialog asks 'Are you sure you want to delete the category "Cactus"?'
    When I confirm the dialog
    Then the page shows the message "Category deleted successfully"
    And the category list shows exactly:
      | name   | parent |
      | Indoor |        |

  @M1-UI-13
  Scenario: Delete a main category that has one sub-category
    Given these categories exist:
      | name    | parent  |
      | Outdoor |         |
      | Roses   | Outdoor |
    And I am on the Category List page
    When I click Delete on the category "Outdoor"
    And I confirm the dialog
    Then the page shows the message "Category cannot be deleted because it has 1 sub-category."
    And the category list shows exactly:
      | name    | parent  |
      | Outdoor |         |
      | Roses   | Outdoor |
    And the number of categories is 2

  @M1-UI-14
  Scenario: Cancel on Add Category page
    When I type the category name "Ferns" and click Cancel
    Then I am on the page "/admin/categories"
    And the category list is empty and shows "No category found"
    And the number of categories is 0

  @M1-UI-15
  Scenario: Open Edit Category page with an ID that does not exist
    When I open the Edit page of category 9999
    Then the Edit page shows "Category not found" instead of the category form
