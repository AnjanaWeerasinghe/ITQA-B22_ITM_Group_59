@M3 @API
Feature: M3 Sales Management and Dashboard - Admin API

  @M3-API-01
  Scenario: Get Dashboard summary counts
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
    When Admin sends sales API GET "/api/admin/dashboard/summary"
    Then the sales API status code is 200
    And the sales API response contains:
      | success                        | true                                     |
      | message                        | Dashboard summary retrieved successfully |
      | data.categories.mainCategories | 2                                        |
      | data.categories.subCategories  | 3                                        |
      | data.plants.total              | 6                                        |
      | data.plants.lowStock           | 2                                        |
      | data.sales.total               | 3                                        |
      | data.sales.revenue             | 50.50                                    |
      | data.users.total               | 4                                        |
      | data.users.active              | 3                                        |
      | data.users.inactive            | 1                                        |
    And the sales API response has no "errors" field

  @M3-API-02
  Scenario: Reject Dashboard summary with a Client token
    When Client sends GET "/api/admin/dashboard/summary"
    Then the status code is 403
    And the response contains:
      | success | false                                              |
      | message | You do not have permission to access this resource |
    And the response has no "data" field

  @M3-API-03
  Scenario: Reject Dashboard summary without a token
    When Guest sends GET "/api/admin/dashboard/summary"
    Then the status code is 401
    And the response contains:
      | success | false                   |
      | message | Authentication required |
    And the response has no "data" field

  @M3-API-04
  Scenario: List plants in stock for the Sell Plant dropdown
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
      | Peace Lily  | Succulent | 15.00 | 0        |
    When Admin sends sales API GET "/api/admin/plants/in-stock"
    Then the sales API status code is 200
    And the sales API response contains:
      | success | true                                  |
      | message | In-stock plants retrieved successfully |
    And the in-stock plants API returns exactly these labels in order:
      | Aloe Vera (Stock: 3)    |
      | Snake Plant (Stock: 10) |
    And the sales API response has no "errors" field

  @M3-API-05
  Scenario: Create an Admin sale
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Admin sends sales API POST "/api/admin/sales" with body:
      """
      {"plantId": 1, "quantity": 2}
      """
    Then the sales API status code is 201
    And the sales API response contains:
      | success           | true                        |
      | message           | Sale completed successfully |
      | data.plantId      | 1                           |
      | data.plantName    | Snake Plant                 |
      | data.quantity     | 2                           |
      | data.unitPrice    | 12.50                       |
      | data.totalPrice   | 25.00                       |
      | data.customer     | Admin                       |
      | data.customerType | ADMIN                       |
    And the sales API response field "data.soldDate" is an ISO 8601 UTC timestamp
    And the sales API response has no "errors" field
    When Admin sends GET "/api/admin/plants/1"
    Then the status code is 200
    And the response contains:
      | data.quantity | 8 |

  @M3-API-06
  Scenario: Reject Admin sale above available stock
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
    When Admin sends POST "/api/admin/sales" with body:
      """
      {"plantId": 2, "quantity": 4}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                          |
      | message         | Validation failed              |
      | errors.quantity | Only 3 items available in stock |
    And the response has no "data" field
    And the number of sales is 0
    When Admin sends GET "/api/admin/plants/2"
    Then the response contains:
      | data.quantity | 3 |

  @M3-API-07
  Scenario: Reject Admin sale of an out-of-stock plant
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
      | Peace Lily  | Succulent | 15.00 | 0        |
    When Admin sends POST "/api/admin/sales" with body:
      """
      {"plantId": 3, "quantity": 1}
      """
    Then the status code is 409
    And the response contains:
      | success | false                      |
      | message | This plant is out of stock |
    And the response has no "data" field
    And the number of sales is 0
    When Admin sends GET "/api/admin/plants/3"
    Then the response contains:
      | data.quantity | 0 |

  @M3-API-08
  Scenario: Reject Admin sale of a plant that does not exist
    When Admin sends POST "/api/admin/sales" with body:
      """
      {"plantId": 9999, "quantity": 1}
      """
    Then the status code is 400
    And the response contains:
      | success        | false             |
      | message        | Validation failed |
      | errors.plantId | Plant not found   |
    And the response has no "data" field
    And the number of sales is 0

  @M3-API-09
  Scenario: Reject Admin sale without plantId
    When Admin sends POST "/api/admin/sales" with body:
      """
      {"quantity": 1}
      """
    Then the status code is 400
    And the response contains:
      | success        | false             |
      | message        | Validation failed |
      | errors.plantId | Plant is required |
    And the response has no "data" field
    And the number of sales is 0

  @M3-API-10
  Scenario: Reject Admin sale with a decimal quantity
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Admin sends POST "/api/admin/sales" with body:
      """
      {"plantId": 1, "quantity": 2.5}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                          |
      | message         | Validation failed              |
      | errors.quantity | Quantity must be a whole number |
    And the response has no "data" field
    And the number of sales is 0
    When Admin sends GET "/api/admin/plants/1"
    Then the response contains:
      | data.quantity | 10 |

  @M3-API-11
  Scenario: List only Client purchases in sales
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 10       |
    And the Admin sold 1 of "Snake Plant"
    And the Admin sold 2 of "Aloe Vera"
    And client "user" bought 1 of "Snake Plant"
    When Admin sends GET "/api/admin/sales?customerType=CLIENT"
    Then the status code is 200
    And the response contains:
      | success                      | true                         |
      | message                      | Sales retrieved successfully |
      | data.totalElements           | 1                            |
      | data.content[0].customer     | user                         |
      | data.content[0].customerType | CLIENT                       |
    And the response has no "errors" field

  @M3-API-12
  Scenario: Reject sales list when soldFrom is after soldTo
    When Admin sends GET "/api/admin/sales?soldFrom=2026-11-20&soldTo=2026-11-10"
    Then the status code is 400
    And the response contains:
      | success | false                              |
      | message | soldFrom must be on or before soldTo |
    And the response has no "data" field

  @M3-API-13
  Scenario: Search sales with the % character
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And the Admin sold 1 of "Snake Plant"
    And client "user" bought 1 of "Snake Plant"
    When Admin sends GET "/api/admin/sales?search=%25"
    Then the status code is 200
    And the response contains:
      | success            | true                         |
      | message            | Sales retrieved successfully |
      | data.totalElements | 0                            |
      | data.content       | []                           |
    And the response has no "errors" field

  @M3-API-14
  Scenario: Delete a Client purchase from the sales list
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name      | category  | price | quantity |
      | Aloe Vera | Succulent | 8.50  | 3        |
    And client "user" bought 1 of "Aloe Vera"
    # BUG-001: Client purchases do not reduce stock, so set the precondition stock explicitly.
    And the stock of "Aloe Vera" is set to 2
    When Admin sends DELETE "/api/admin/sales/1"
    Then the status code is 200
    And the response contains:
      | success | true                      |
      | message | Sale deleted successfully |
    When Admin sends GET "/api/admin/plants/1"
    Then the status code is 200
    And the response contains:
      | data.quantity | 3 |
    When Client sends GET "/api/client/purchases"
    Then the status code is 200
    And the response contains:
      | data.totalElements | 0  |
      | data.content       | [] |

  @M3-API-15
  Scenario: Delete a sale that does not exist
    When Admin sends DELETE "/api/admin/sales/9999"
    Then the status code is 404
    And the response contains:
      | success | false          |
      | message | Sale not found |
    And the response has no "data" field
