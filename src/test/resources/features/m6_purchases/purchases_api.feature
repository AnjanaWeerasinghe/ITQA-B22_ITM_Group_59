@M6 @API
Feature: M6 Buy Plant and My Purchases - Client Protected API

  @M6-API-01
  Scenario: Get Buy Plant data for an in-stock plant
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Client sends GET "/api/client/plants/1/buy-info"
    Then the status code is 200
    And the response contains:
      | success             | true                                    |
      | message             | Purchase details retrieved successfully |
      | data.plantId        | 1                                       |
      | data.plantName      | Snake Plant                             |
      | data.unitPrice      | 12.5                                    |
      | data.availableStock | 10                                      |
      | data.outOfStock     | false                                   |

  @M6-API-02
  Scenario: Get Buy Plant data for a plant that does not exist
    When Client sends GET "/api/client/plants/9999/buy-info"
    Then the status code is 404
    And the response contains:
      | success | false           |
      | message | Plant not found |
    And the response has no "data" field

  # BUG-001: the stock stays 10, so the last check fails.
  @M6-API-03 @BUG-001
  Scenario: Buy a plant
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Client buys 2 of plant 1 through the purchases API
    Then the purchase is created with status 201 and contains:
      | success         | true                             |
      | message         | Purchase completed successfully. |
      | data.plantId    | 1                                |
      | data.plantName  | Snake Plant                      |
      | data.quantity   | 2                                |
      | data.unitPrice  | 12.5                             |
      | data.totalPrice | 25.0                             |
    And the created purchase has a new ID and an ISO 8601 UTC purchase date
    When Client sends GET "/api/client/plants/1/buy-info"
    Then the status code is 200
    And the response contains:
      | data.availableStock | 8 |

  # BUG-001: the stock stays 3, so the last check fails.
  @M6-API-04 @BUG-001
  Scenario: Buy the entire remaining stock
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
    When Client sends POST "/api/client/purchases" with body:
      """
      {"plantId": 2, "quantity": 3}
      """
    Then the status code is 201
    And the response contains:
      | success         | true                             |
      | message         | Purchase completed successfully. |
      | data.plantId    | 2                                |
      | data.plantName  | Aloe Vera                        |
      | data.quantity   | 3                                |
      | data.unitPrice  | 8.5                              |
      | data.totalPrice | 25.5                             |
    When Client sends GET "/api/client/plants/2/buy-info"
    Then the status code is 200
    And the response contains:
      | data.availableStock | 0 |

  @M6-API-05
  Scenario: Reject buying more than the stock
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Client sends POST "/api/client/purchases" with body:
      """
      {"plantId": 1, "quantity": 11}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                            |
      | message         | Validation failed                |
      | errors.quantity | Only 10 items available in stock |
    And the response has no "data" field
    When Client sends GET "/api/client/plants/1/buy-info"
    Then the status code is 200
    And the response contains:
      | data.availableStock | 10 |
    And the number of sales is 0

  @M6-API-06
  Scenario: Reject buying an out-of-stock plant
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
      | Aloe Vera   | Succulent | 8.50  | 3        |
      | Peace Lily  | Succulent | 15.00 | 0        |
    When Client sends POST "/api/client/purchases" with body:
      """
      {"plantId": 3, "quantity": 1}
      """
    Then the status code is 409
    And the response contains:
      | success | false                      |
      | message | This plant is out of stock |
    And the response has no "data" field
    And the number of sales is 0

  @M6-API-07
  Scenario: Reject quantity 0
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Client sends POST "/api/client/purchases" with body:
      """
      {"plantId": 1, "quantity": 0}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                           |
      | message         | Validation failed               |
      | errors.quantity | Quantity must be greater than 0 |
    And the response has no "data" field
    When Client sends GET "/api/client/plants/1/buy-info"
    Then the status code is 200
    And the response contains:
      | data.availableStock | 10 |

  @M6-API-08
  Scenario: Reject a decimal quantity
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Client sends POST "/api/client/purchases" with body:
      """
      {"plantId": 1, "quantity": 1.5}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                           |
      | message         | Validation failed               |
      | errors.quantity | Quantity must be a whole number |
    And the response has no "data" field
    When Client sends GET "/api/client/plants/1/buy-info"
    Then the status code is 200
    And the response contains:
      | data.availableStock | 10 |

  @M6-API-09
  Scenario: Reject a missing quantity
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Client sends POST "/api/client/purchases" with body:
      """
      {"plantId": 1}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                |
      | message         | Validation failed    |
      | errors.quantity | Quantity is required |
    And the response has no "data" field

  @M6-API-10
  Scenario: Reject buying a plant that does not exist
    When Client sends POST "/api/client/purchases" with body:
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

  # BUG-001: the stock stays 10, so the last check fails.
  @M6-API-11 @BUG-001
  Scenario: Accept numbers sent as text
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Client sends POST "/api/client/purchases" with body:
      """
      {"plantId": "1", "quantity": "3"}
      """
    Then the status code is 201
    And the response contains:
      | success         | true                             |
      | message         | Purchase completed successfully. |
      | data.plantId    | 1                                |
      | data.plantName  | Snake Plant                      |
      | data.quantity   | 3                                |
      | data.unitPrice  | 12.5                             |
      | data.totalPrice | 37.5                             |
    When Client sends GET "/api/client/plants/1/buy-info"
    Then the status code is 200
    And the response contains:
      | data.availableStock | 7 |

  # BUG-002: nimal_06's purchase is returned too, so totalElements is 3.
  # The sale dates are set so that Aloe Vera is clearly the later purchase.
  @M6-API-12 @BUG-002
  Scenario: List only the logged-in Client's purchases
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
    When Client sends GET "/api/client/purchases"
    Then the status code is 200
    And the response contains:
      | success                   | true                             |
      | message                   | Purchases retrieved successfully |
      | data.page                 | 1                                |
      | data.size                 | 10                               |
      | data.totalElements        | 2                                |
      | data.content[0].plantName | Aloe Vera                        |
      | data.content[0].quantity  | 1                                |
      | data.content[1].plantName | Snake Plant                      |
      | data.content[1].quantity  | 2                                |

  @M6-API-13
  Scenario: Reject an invalid sortBy value on My Purchases
    When Client sends GET "/api/client/purchases?sortBy=unitPrice"
    Then the status code is 400
    And the response contains:
      | success | false                                                                        |
      | message | Invalid sortBy value. Allowed: purchaseDate, plantName, quantity, totalPrice |
    And the response has no "data" field

  @M6-API-14
  Scenario: Reject My Purchases without a token
    When Guest sends GET "/api/client/purchases"
    Then the status code is 401
    And the response contains:
      | success | false                   |
      | message | Authentication required |
    And the response has no "data" field

  @M6-API-15
  Scenario: Reject a purchase with an Admin token
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Admin sends POST "/api/client/purchases" with body:
      """
      {"plantId": 1, "quantity": 1}
      """
    Then the status code is 403
    And the response contains:
      | success | false                                              |
      | message | You do not have permission to access this resource |
    And the response has no "data" field
    When Client sends GET "/api/client/plants/1/buy-info"
    Then the status code is 200
    And the response contains:
      | data.availableStock | 10 |
