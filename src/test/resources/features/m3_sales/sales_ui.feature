@M3 @UI
Feature: M3 Sales Management and Dashboard - Admin App pages

  Background:
    Given admin is logged in to the Admin App

  @M3-UI-01
  Scenario: Dashboard summary counts
    Given these categories exist:
      | name      | parent  |
      | Indoor    |         |
      | Outdoor   |         |
      | Succulent | Indoor  |
      | Palms     | Indoor  |
      | Roses     | Outdoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 10       |
      | Areca Palm  | Palms     | 18.00 | 6        |
      | Red Rose    | Roses     | 15.00 | 5        |
      | Jade Plant  | Succulent | 14.00 | 3        |
      | Peace Lily  | Roses     | 15.00 | 0        |
    And client "nimal_06" is registered
    And client "amal_05" is registered
    And client "kamal_01" is registered
    And client "kamal_01" is inactive
    And the Admin sold 2 of "Snake Plant"
    And client "user" bought 2 of "Aloe Vera"
    And client "nimal_06" bought 1 of "Aloe Vera"
    When I open the Admin Dashboard page
    Then the Admin Dashboard summary shows:
      | mainCategories | 2     |
      | subCategories  | 3     |
      | totalPlants    | 6     |
      | lowStock       | 2     |
      | totalSales     | 3     |
      | totalRevenue   | 50.50 |
      | totalUsers     | 4     |
      | activeUsers    | 3     |
      | inactiveUsers  | 1     |

  @M3-UI-02
  Scenario: Dashboard counts match the list pages
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
      | Palms     | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Palms     | 8.50  | 4        |
    And client "nimal_06" is registered
    And the Admin sold 1 of "Snake Plant"
    And client "user" bought 2 of "Aloe Vera"
    Then every Admin Dashboard total matches its list page total

  @M3-UI-03
  Scenario: Sales list content and default sort
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 10       |
    And the Admin sold 2 of "Snake Plant"
    And sale 1 was made at "2026-11-14 06:30:00" UTC
    And client "user" bought 1 of "Aloe Vera"
    And sale 2 was made at "2026-11-15 06:30:00" UTC
    When I am on the Admin Sales List page
    Then the sales list is sorted by "soldDate" descending
    And the sales list shows exactly:
      | plant       | quantity | total | customer |
      | Aloe Vera   | 1        | 8.50  | user     |
      | Snake Plant | 2        | 25.00 | Admin    |
    And every row in the sales list shows a formatted sold date

  @M3-UI-04
  Scenario: Search sales for 'admin'
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 10       |
    And the Admin sold 1 of "Snake Plant"
    And sale 1 was made at "2026-11-14 06:30:00" UTC
    And the Admin sold 2 of "Aloe Vera"
    And sale 2 was made at "2026-11-15 06:30:00" UTC
    And client "user" bought 1 of "Snake Plant"
    And sale 3 was made at "2026-11-16 06:30:00" UTC
    And I am on the Admin Sales List page
    When I search the sales list for "admin"
    Then the sales list shows exactly:
      | plant       | quantity | total | customer |
      | Aloe Vera   | 2        | 17.00 | Admin    |
      | Snake Plant | 1        | 12.50 | Admin    |

  @M3-UI-05
  Scenario: Filter sales by customer type Client
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 10       |
    And the Admin sold 1 of "Snake Plant"
    And sale 1 was made at "2026-11-14 06:30:00" UTC
    And the Admin sold 2 of "Aloe Vera"
    And sale 2 was made at "2026-11-15 06:30:00" UTC
    And client "user" bought 1 of "Snake Plant"
    And sale 3 was made at "2026-11-16 06:30:00" UTC
    And I am on the Admin Sales List page
    Then the sales customer type filter is set to "All"
    And the sales list shows exactly:
      | plant       | quantity | total | customer |
      | Snake Plant | 1        | 12.50 | user     |
      | Aloe Vera   | 2        | 17.00 | Admin    |
      | Snake Plant | 1        | 12.50 | Admin    |
    When I filter the sales list by customer type "Client"
    Then the sales list shows exactly:
      | plant       | quantity | total | customer |
      | Snake Plant | 1        | 12.50 | user     |

  # SRS v2.2, section 6.5.1: page displays '"Sold to" must be on or after "Sold from"' below Sold to.
  @M3-UI-06
  Scenario: Sold date filter with From date after To date
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And the Admin sold 1 of "Snake Plant"
    And I am on the Admin Sales List page
    When I filter the sales list from "2026-11-20" to "2026-11-10"
    Then the sales list sold-to date error is '"Sold to" must be on or after "Sold from"' in red
    And the sales list shows exactly:
      | plant       | quantity | total | customer |
      | Snake Plant | 1        | 12.50 | Admin    |

  # SRS v2.2, section 4.9: date filters use Sri Lanka calendar days; midday UTC (12:00 SLST) is the same date in both.
  @M3-UI-07
  Scenario: Sold date filter with the same From and To date
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 10       |
    And the Admin sold 1 of "Snake Plant"
    And sale 1 was made at "2026-11-15 06:30:00" UTC
    And client "user" bought 1 of "Aloe Vera"
    And sale 2 was made at "2026-11-16 06:30:00" UTC
    And I am on the Admin Sales List page
    When I filter the sales list from "2026-11-15" to "2026-11-15"
    Then the sales list shows exactly:
      | plant       | quantity | total | customer |
      | Snake Plant | 1        | 12.50 | Admin    |

  @M3-UI-08
  Scenario: Empty sales list message
    When I am on the Admin Sales List page
    Then the sales list is empty and shows "No sales found"

  @M3-UI-09
  Scenario: Sell Plant dropdown contents and format
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
      | Peace Lily  | Succulent | 15.00 | 0        |
    When I open the Sell Plant page
    Then the Sell Plant dropdown lists only these in-stock plants in order:
      | Aloe Vera (Stock: 3)    |
      | Snake Plant (Stock: 10) |

  @M3-UI-10
  Scenario: Complete a valid Admin sale
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When on the Sell Plant page I sell "Snake Plant" with quantity "2"
    Then I am on the page "/admin/sales"
    And the page shows the message "Sale completed successfully"
    And the sales list shows exactly:
      | plant       | quantity | total | customer |
      | Snake Plant | 2        | 25.00 | Admin    |
    And after the sales action the stock of plant 1 is 8

  @M3-UI-11
  Scenario: Sell Plant without selecting a plant
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When on the Sell Plant page I submit quantity "1" without selecting a plant
    Then the Sell Plant plant error is "Plant is required" in red
    And the number of sales is 0

  @M3-UI-12
  Scenario: Sell Plant with quantity 0
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When on the Sell Plant page I sell "Snake Plant" with quantity "0"
    Then the Sell Plant quantity error is "Quantity must be greater than 0" in red
    And the number of sales is 0
    And after the sales action the stock of plant 1 is 10

  @M3-UI-13
  Scenario: Sell Plant with quantity above stock
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 8.50  | 3        |
    When on the Sell Plant page I sell "Aloe Vera" with quantity "4"
    Then I am on the page "/admin/sales/new"
    And the Sell Plant quantity error is "Only 3 items available in stock" in red
    And the number of sales is 0
    And after the sales action the stock of plant 1 is 3

  @M3-UI-14
  Scenario: Delete an Admin sale after confirming
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And the Admin sold 2 of "Snake Plant"
    And I am on the Admin Sales List page
    When I click Delete on the sale of "Snake Plant" to "Admin"
    Then the dialog asks 'Are you sure you want to delete the sale of 2 × "Snake Plant" to Admin? The quantity will be returned to stock.'
    When I confirm the dialog
    Then the page shows the message "Sale deleted successfully"
    And the sales list is empty and shows "No sales found"
    And after the sales action the stock of plant 1 is 10

  @M3-UI-15
  Scenario: Existing sale keeps its price after a plant price change
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And the Admin sold 2 of "Snake Plant"
    When for the sales price check I change plant 1 price to "20" on the Edit Plant page
    And I am on the Admin Sales List page
    Then the sales list shows exactly:
      | plant       | quantity | total | customer |
      | Snake Plant | 2        | 25.00 | Admin    |
