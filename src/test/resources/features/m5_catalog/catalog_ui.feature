@M5 @UI
Feature: M5 Registration, Navigation, Plant Catalog and Plant Details - Client App

  @M5-UI-01
  Scenario: Register with valid details
    When I register with the following details:
      | fullName        | John Perera           |
      | email           | john.test@example.com |
      | username        | john_01               |
      | password        | John@1234             |
      | confirmPassword | John@1234             |
    Then I am on the page "/client/login"
    And the page shows the message "Registration successful. Please log in."
    And the Client header shows Guest links only

  @M5-UI-02
  Scenario: Submit an empty registration form
    When I submit an empty registration form
    Then the registration form shows these errors in red:
      | fullName        | Full name is required        |
      | email           | Email is required            |
      | username        | Username is required         |
      | password        | Password is required         |
      | confirmPassword | Please confirm your password |
    And the number of users is 1

  @M5-UI-03
  Scenario: Register with an email without a valid top-level domain
    When I register with the following details:
      | fullName        | John Perera |
      | email           | john@mail.c |
      | username        | john_01     |
      | password        | John@1234   |
      | confirmPassword | John@1234   |
    Then the registration email error is "Please enter a valid email address" in red
    And the number of users is 1

  @M5-UI-04
  Scenario: Register with a 3-character username
    When I register with the following details:
      | fullName        | John Perera           |
      | email           | john.test@example.com |
      | username        | abc                   |
      | password        | John@1234             |
      | confirmPassword | John@1234             |
    Then the registration username error is "Username must be between 4 and 20 characters" in red

  @M5-UI-05
  Scenario: Register with a hyphen in the username
    When I register with the following details:
      | fullName        | John Perera           |
      | email           | john.test@example.com |
      | username        | john-01               |
      | password        | John@1234             |
      | confirmPassword | John@1234             |
    Then the registration username error is "Username can only contain letters, numbers and underscores" in red

  @M5-UI-06
  Scenario: Register with a password that has no uppercase letter
    When I register with the following details:
      | fullName        | John Perera           |
      | email           | john.test@example.com |
      | username        | john_01               |
      | password        | john@1234             |
      | confirmPassword | john@1234             |
    Then the registration password error is "Password must contain at least one uppercase letter, one lowercase letter and one number" in red

  @M5-UI-07
  Scenario: Register with mismatched Confirm Password
    When I register with the following details:
      | fullName        | John Perera           |
      | email           | john.test@example.com |
      | username        | john_01               |
      | password        | John@1234             |
      | confirmPassword | John@1235             |
    Then the registration confirmPassword error is "Passwords do not match" in red
    And the number of users is 1

  @M5-UI-08
  Scenario: Register with an existing username in different case
    When I register with the following details:
      | fullName        | John Perera           |
      | email           | john.test@example.com |
      | username        | USER                  |
      | password        | John@1234             |
      | confirmPassword | John@1234             |
    Then the registration username error is "Username is already taken" in red
    And the number of users is 1

  @M5-UI-09
  Scenario: Logged-in Client opening the Registration page
    Given "user" is logged in to the Client App
    When I open "/client/register"
    Then I am on the page "/client/plants"

  @M5-UI-10
  Scenario: Guest header and /client redirect
    When I open "/client"
    Then I am on the page "/client/plants"
    And the Client header shows Guest links only

  @M5-UI-11
  Scenario: Plant Catalog default view
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name         | category  | price | quantity |
      | Aloe Vera    | Succulent | 8.50  | 10       |
      | Bamboo Palm  | Succulent | 20.00 | 8        |
      | Cactus Mix   | Succulent | 11.00 | 6        |
      | Daisy Fern   | Succulent | 9.00  | 7        |
      | Ficus Tree   | Succulent | 25.00 | 9        |
      | Ivy Creeper  | Succulent | 7.50  | 12       |
      | Jade Plant   | Succulent | 14.00 | 15       |
      | Money Tree   | Succulent | 18.00 | 6        |
      | Orchid Bloom | Succulent | 22.00 | 5        |
      | Peace Lily   | Succulent | 15.00 | 10       |
      | Rose Bush    | Succulent | 16.00 | 8        |
      | Snake Plant  | Succulent | 12.50 | 10       |
      | Tulip Bulb   | Succulent | 6.00  | 11       |
    And I am on the Plant Catalog page
    Then the catalog shows 12 plants sorted by name ascending
    And every catalog plant card shows name, category, price, stock badge and Buy button
    And the catalog plant "Aloe Vera" shows price "8.50"
    When I go to page 2
    Then the catalog shows exactly these plants:
      | Tulip Bulb |

  @M5-UI-12 @BUG-006
  Scenario: Catalog stock badge rules
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Peace Lily  | Succulent | 15.00 | 0        |
      | Aloe Vera   | Succulent | 8.50  | 3        |
      | Snake Plant | Succulent | 12.50 | 5        |
    And I am on the Plant Catalog page
    Then the catalog plant "Peace Lily" has a "red" badge "Out of Stock" and Buy button enabled is false
    And the catalog plant "Aloe Vera" has a "orange" badge "Only 3 left" and Buy button enabled is true
    And the catalog plant "Snake Plant" has a "green" badge "In Stock" and Buy button enabled is true

  # SRS v2.2, section 7.3: main category option is labelled "All Indoor" and applies immediately.
  @M5-UI-13
  Scenario: Filter catalog by a main category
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
      | Areca Palm | Palms     | 18.00 | 5        |
      | Red Rose   | Roses     | 12.00 | 5        |
    And I am on the Plant Catalog page
    Then the catalog category filter offers:
      | All categories |
      | All Indoor     |
      | Palms          |
      | Succulent      |
      | All Outdoor    |
      | Roses          |
    When I filter the catalog by category "All Indoor"
    Then the catalog shows exactly these plants:
      | Aloe Vera  |
      | Areca Palm |

  @M5-UI-14
  Scenario: Guest clicking Buy is returned to Buy Plant after login
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And I am on the Plant Catalog page
    When I click Buy on "Snake Plant" in the catalog
    Then I am on the page "/client/login"
    When I log in on the Client Login page as "user" with password "User@123"
    Then I am on the page "/client/plants/1/buy"

  @M5-UI-15
  Scenario: Plant Details page content
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
    When I open the Plant Details page for plant 2
    Then the Plant Details page shows:
      | name       | Aloe Vera          |
      | category   | Indoor > Succulent |
      | price      | 8.50               |
      | badgeText  | Only 3 left        |
      | badgeColor | orange             |
      | buyEnabled | true               |
    When I click Back to Catalog on the Plant Details page
    Then I am on the page "/client/plants"
