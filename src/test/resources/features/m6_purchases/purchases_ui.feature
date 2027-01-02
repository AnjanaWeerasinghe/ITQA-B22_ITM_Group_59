@M6 @UI
Feature: M6 Buy Plant and My Purchases - Client App

  @M6-UI-01
  Scenario: Buy Plant page details, default quantity and total
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And "user" is logged in to the Client App
    And I am on the Buy Plant page of plant 1
    Then the Buy Plant page shows:
      | plant          | Snake Plant |
      | unitPrice      | 12.50       |
      | availableStock | 10          |
      | quantity       | 1           |
    And the Buy Plant total price is "12.50"
    When I enter "3" as the Buy Plant quantity
    Then the Buy Plant total price is "37.50"

  # BUG-001: the stock stays 10. The stock is checked last, so everything else is still tested.
  @M6-UI-02 @BUG-001
  Scenario: Complete a valid purchase
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And "user" is logged in to the Client App
    And I am on the Buy Plant page of plant 1
    When I enter "2" as the Buy Plant quantity
    And I click Confirm Purchase
    Then I am on the page "/client/purchases"
    And the page shows the message "Purchase completed successfully."
    And My Purchases shows exactly:
      | plant       | quantity | unit price | total |
      | Snake Plant | 2        | 12.50      | 25.00 |
    Given admin is logged in to the Admin App
    When I open "/admin/sales"
    Then the sales list shows exactly:
      | plant       | quantity | total | customer |
      | Snake Plant | 2        | 25.00 | user     |
    When I open the Plant List page
    Then the plant "Snake Plant" shows price "12.50" and quantity "8"

  @M6-UI-03
  Scenario: Open Buy Plant for an out-of-stock plant by URL
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
      | Peace Lily  | Succulent | 15.00 | 0        |
    And "user" is logged in to the Client App
    When I open "/client/plants/3/buy"
    Then the Buy Plant page shows the out-of-stock message "This plant is out of stock"
    And the Confirm Purchase button is disabled

  @M6-UI-04
  Scenario: Open Buy Plant for a plant ID that does not exist
    Given "user" is logged in to the Client App
    When I open "/client/plants/9999/buy"
    Then the Buy Plant page shows "Plant not found" instead of the purchase form

  @M6-UI-05
  Scenario: Buy with an empty quantity
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And "user" is logged in to the Client App
    And I am on the Buy Plant page of plant 1
    When I enter "" as the Buy Plant quantity
    And I click Confirm Purchase
    Then the Buy Plant quantity error is "Quantity is required" in red
    And the number of sales is 0
    And after the purchase attempt the stock of "Snake Plant" is 10

  # BUG-009: the page shows "Quantity must be at least 1".
  @M6-UI-06 @BUG-009
  Scenario: Buy with quantity 0
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And "user" is logged in to the Client App
    And I am on the Buy Plant page of plant 1
    When I enter "0" as the Buy Plant quantity
    And I click Confirm Purchase
    Then the Buy Plant quantity error is "Quantity must be greater than 0" in red
    And the number of sales is 0

  @M6-UI-07
  Scenario: Buy with a decimal quantity
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And "user" is logged in to the Client App
    And I am on the Buy Plant page of plant 1
    When I enter "1.5" as the Buy Plant quantity
    And I click Confirm Purchase
    Then the Buy Plant quantity error is "Quantity must be a whole number" in red
    And the number of sales is 0

  @M6-UI-08
  Scenario: Buy one more than the available stock
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And "user" is logged in to the Client App
    And I am on the Buy Plant page of plant 1
    When I enter "11" as the Buy Plant quantity
    And I click Confirm Purchase
    Then the Buy Plant quantity error is "Only 10 items available in stock" in red
    And I am on the page "/client/plants/1/buy"
    And the number of sales is 0
    And after the purchase attempt the stock of "Snake Plant" is 10

  # The Admin's sale goes through the API, in place of the second browser. The Client's page is not reloaded.
  @M6-UI-09
  Scenario: Stock drops after the Buy Plant page has loaded
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And "user" is logged in to the Client App
    And I am on the Buy Plant page of plant 1
    Then the Buy Plant page shows:
      | availableStock | 10 |
    Given the Admin sold 8 of "Snake Plant"
    When I enter "5" as the Buy Plant quantity
    And I click Confirm Purchase
    Then the Buy Plant quantity error is "Only 2 items available in stock" in red
    And I am on the page "/client/plants/1/buy"
    And after the purchase attempt the stock of "Snake Plant" is 2

  @M6-UI-10
  Scenario: Cancel on Buy Plant page
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And "user" is logged in to the Client App
    And I am on the Buy Plant page of plant 1
    When I enter "2" as the Buy Plant quantity
    And I click Cancel on the Buy Plant page
    Then I am on the page "/client/plants/1"
    And the number of sales is 0
    And after the purchase attempt the stock of "Snake Plant" is 10

  # BUG-002: nimal_06's purchase is listed too.
  # The sale dates are set so that Aloe Vera is clearly the later purchase.
  @M6-UI-11 @BUG-002
  Scenario: My Purchases shows only own purchases, newest first
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
    And client "nimal_06" is registered
    And client "user" bought 2 of "Snake Plant"
    And client "user" bought 1 of "Aloe Vera"
    And client "nimal_06" bought 1 of "Snake Plant"
    And sale 1 was made at "2026-11-15 06:00:00" UTC
    And sale 2 was made at "2026-11-16 06:00:00" UTC
    And "user" is logged in to the Client App
    When I open the My Purchases page
    Then My Purchases has the columns:
      | Plant         |
      | Quantity      |
      | Unit Price    |
      | Total Price   |
      | Purchase Date |
    And every My Purchases row shows a purchase date
    And My Purchases shows exactly:
      | plant       | quantity | unit price | total |
      | Aloe Vera   | 1        | 8.50       | 8.50  |
      | Snake Plant | 2        | 12.50      | 25.00 |

  @M6-UI-12
  Scenario: Sort My Purchases by Total price
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
    And client "user" bought 2 of "Snake Plant"
    And client "user" bought 1 of "Aloe Vera"
    And client "user" bought 3 of "Snake Plant"
    And "user" is logged in to the Client App
    When I open the My Purchases page
    And I click the Total Price header of My Purchases
    Then the My Purchases totals from top to bottom are:
      | 8.50  |
      | 25.00 |
      | 37.50 |
    When I click the Total Price header of My Purchases
    Then the My Purchases totals from top to bottom are:
      | 37.50 |
      | 25.00 |
      | 8.50  |

  @M6-UI-13
  Scenario: My Purchases with no purchases
    Given client "nimal_06" is registered
    And "nimal_06" is logged in to the Client App
    When I open the My Purchases page
    Then My Purchases is empty and shows "You have not made any purchases yet."

  @M6-UI-14
  Scenario: My Purchases keeps the unit price paid
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
    And client "user" bought 2 of "Aloe Vera"
    And "user" is logged in to the Client App
    When I open the My Purchases page
    Then My Purchases shows exactly:
      | plant     | quantity | unit price | total |
      | Aloe Vera | 2        | 8.50       | 17.00 |
    Given admin is logged in to the Admin App
    When I edit plant 2 to change its price to "9.75"
    Then the page shows the message "Plant updated successfully"
    When I open the My Purchases page
    Then My Purchases shows exactly:
      | plant     | quantity | unit price | total |
      | Aloe Vera | 2        | 8.50       | 17.00 |
    Given I am on the Buy Plant page of plant 2
    Then the Buy Plant page shows:
      | plant     | Aloe Vera |
      | unitPrice | 9.75      |

  @M6-UI-15
  Scenario: Guest opening My Purchases
    When I open "/client/purchases"
    Then I am on the page "/client/login"
    When I log in on the Client Login page as "user" with password "User@123"
    Then I am on the page "/client/purchases"
