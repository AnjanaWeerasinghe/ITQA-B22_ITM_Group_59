@M2 @API
Feature: M2 Plant Management - Admin API

  @M2-API-01
  Scenario: Create a plant with valid data
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "Snake Plant", "categoryId": 3, "price": 12.5, "quantity": 10}
      """
    Then the status code is 201
    And the response contains:
      | success           | true                       |
      | message           | Plant created successfully |
      | data.name         | Snake Plant                |
      | data.categoryId   | 3                          |
      | data.categoryName | Succulent                  |
      | data.price        | 12.5                       |
      | data.quantity     | 10                         |
      | data.lowStock     | false                      |
    And the response has no "errors" field

  @M2-API-02
  Scenario: Create a plant at the maximum price 10000.00
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "Golden Bonsai", "categoryId": 3, "price": 10000.0, "quantity": 1}
      """
    Then the status code is 201
    And the response contains:
      | success         | true                       |
      | message         | Plant created successfully |
      | data.name       | Golden Bonsai              |
      | data.categoryId | 3                          |
      | data.price      | 10000.0                    |
      | data.quantity   | 1                          |
      | data.lowStock   | true                       |
    And the response has no "errors" field

  @M2-API-03
  Scenario: Accept a price with a trailing zero in the third decimal
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name":"Money Tree","categoryId":3,"price":10.500,"quantity":8}
      """
    Then the status code is 201
    And the response contains:
      | success         | true                       |
      | message         | Plant created successfully |
      | data.name       | Money Tree                 |
      | data.categoryId | 3                          |
      | data.price      | 10.5                       |
      | data.quantity   | 8                          |
      | data.lowStock   | false                      |
    And the response has no "errors" field

  @M2-API-04
  Scenario: Reject a price with three decimal places
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "Rubber Plant", "categoryId": 3, "price": 12.345, "quantity": 5}
      """
    Then the status code is 400
    And the response contains:
      | success      | false                                    |
      | message      | Validation failed                        |
      | errors.price | Price can have at most 2 decimal places  |
    And the response has no "data" field

  @M2-API-05
  Scenario: Reject a negative price
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "Cheap Fern", "categoryId": 3, "price": -5, "quantity": 5}
      """
    Then the status code is 400
    And the response contains:
      | success      | false                         |
      | message      | Validation failed             |
      | errors.price | Price must be greater than 0  |
    And the response has no "data" field

  @M2-API-06
  Scenario: Reject a decimal quantity
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "Half Plant", "categoryId": 3, "price": 9.99, "quantity": 2.5}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                          |
      | message         | Validation failed              |
      | errors.quantity | Quantity must be a whole number |
    And the response has no "data" field

  @M2-API-07
  Scenario: Reject a 26-character plant name
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "Abcdefghijklmnopqrstuvwxyz", "categoryId": 3, "price": 5, "quantity": 5}
      """
    Then the status code is 400
    And the response contains:
      | success     | false                                           |
      | message     | Validation failed                               |
      | errors.name | Plant name must be between 3 and 25 characters  |
    And the response has no "data" field

  @M2-API-08
  Scenario: Reject a duplicate plant name in different case
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "SNAKE PLANT", "categoryId": 3, "price": 11, "quantity": 3}
      """
    Then the status code is 409
    And the response contains:
      | success     | false                      |
      | message     | Validation failed          |
      | errors.name | Plant name already exists  |
    And the response has no "data" field

  @M2-API-09
  Scenario: Reject a plant in a main category
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "Spider Plant", "categoryId": 1, "price": 7.5, "quantity": 6}
      """
    Then the status code is 400
    And the response contains:
      | success           | false                            |
      | message           | Validation failed                |
      | errors.categoryId | Category must be a sub-category  |
    And the response has no "data" field

  @M2-API-10
  Scenario: Reject a plant whose category does not exist
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "Lost Plant", "categoryId": 9999, "price": 7.5, "quantity": 6}
      """
    Then the status code is 400
    And the response contains:
      | success           | false              |
      | message           | Validation failed  |
      | errors.categoryId | Category not found |
    And the response has no "data" field

  @M2-API-11
  Scenario: Reject a plant with no category
    When Admin sends POST "/api/admin/plants" with body:
      """
      {"name": "Orphan Plant", "price": 7.5, "quantity": 6}
      """
    Then the status code is 400
    And the response contains:
      | success           | false                |
      | message           | Validation failed    |
      | errors.categoryId | Category is required |
    And the response has no "data" field

  @M2-API-12
  Scenario: List plants filtered by a main category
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
    When Admin sends GET "/api/admin/plants?categoryId=1"
    Then the status code is 200
    And the response contains:
      | success                            | true                          |
      | message                            | Plants retrieved successfully |
      | data.content[0].name               | Aloe Vera                     |
      | data.content[0].parentCategoryName | Indoor                        |
      | data.content[1].name               | Areca Palm                    |
      | data.content[1].parentCategoryName | Indoor                        |
      | data.page                          | 1                             |
      | data.size                          | 10                            |
      | data.totalElements                 | 2                             |

  @M2-API-13
  Scenario: Update a plant's price and quantity
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Admin sends PUT "/api/admin/plants/1" with body:
      """
      {"name": "Snake Plant", "categoryId": 3, "price": 14, "quantity": 4}
      """
    Then the status code is 200
    And the response contains:
      | success         | true                       |
      | message         | Plant updated successfully |
      | data.id         | 1                          |
      | data.name       | Snake Plant                |
      | data.categoryId | 3                          |
      | data.price      | 14.0                       |
      | data.quantity   | 4                          |
      | data.lowStock   | true                       |

  @M2-API-14
  Scenario: Reject deleting a plant that has sales records
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    And the Admin sold 1 of "Snake Plant"
    When Admin sends DELETE "/api/admin/plants/1"
    Then the status code is 409
    And the response contains:
      | success | false                                                 |
      | message | Plant cannot be deleted because it has sales records. |
    And the response has no "data" field
    And the number of plants is 1

  @M2-API-15
  Scenario: Get a plant that does not exist
    When Admin sends GET "/api/admin/plants/9999"
    Then the status code is 404
    And the response contains:
      | success | false           |
      | message | Plant not found |
    And the response has no "data" field
