@M5 @API
Feature: M5 Registration, Navigation and Plant Catalog - Client Public API

  @M5-API-01
  Scenario: Register a new Client account
    When Guest sends catalog POST "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Amal Silva",
        "email": "amal05@example.com",
        "username": "amal_05",
        "password": "Amal@1234",
        "confirmPassword": "Amal@1234"
      }
      """
    Then the catalog API status code is 201
    And the catalog API response contains:
      | success       | true                                    |
      | message       | Registration successful. Please log in. |
      | data.username | amal_05                                 |
      | data.fullName | Amal Silva                              |
      | data.email    | amal05@example.com                      |
      | data.role     | CLIENT                                  |
      | data.status   | ACTIVE                                  |
    And the catalog API response has a positive integer "data.id"
    And the catalog API response field "data.registeredAt" is an ISO 8601 UTC timestamp
    And the catalog API response has no "token" field at root or in data
    And the catalog API response has no "errors" field at root or in data

  @M5-API-02
  Scenario: Registration ignores a role field
    When Guest sends POST "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Sneaky User",
        "email": "sneaky@example.com",
        "username": "sneaky_01",
        "password": "Sneak@1234",
        "confirmPassword": "Sneak@1234",
        "role": "ADMIN"
      }
      """
    Then the status code is 201
    And the response contains:
      | success       | true                                    |
      | message       | Registration successful. Please log in. |
      | data.username | sneaky_01                               |
      | data.role     | CLIENT                                  |
      | data.status   | ACTIVE                                  |

  @M5-API-03
  Scenario: Reject an existing email in different case
    Given client "amal05" is registered
    When Guest sends POST "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Amal Two",
        "email": "AMAL05@EXAMPLE.COM",
        "username": "amal_two",
        "password": "Amal@1234",
        "confirmPassword": "Amal@1234"
      }
      """
    Then the status code is 409
    And the response contains:
      | success      | false                       |
      | message      | Validation failed           |
      | errors.email | Email is already registered |
    And the response has no "data" field

  @M5-API-04
  Scenario: Reject the reserved Admin username
    When Guest sends POST "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Fake Admin",
        "email": "fakeadmin@example.com",
        "username": "admin",
        "password": "Admin@1234",
        "confirmPassword": "Admin@1234"
      }
      """
    Then the status code is 409
    And the response contains:
      | success         | false                     |
      | message         | Validation failed         |
      | errors.username | Username is already taken |
    And the response has no "data" field

  @M5-API-05
  Scenario: Reject a 21-character username
    When Guest sends POST "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Long Name",
        "email": "long@example.com",
        "username": "abcdefghijklmnopqrstu",
        "password": "Long@1234",
        "confirmPassword": "Long@1234"
      }
      """
    Then the status code is 400
    And the response contains:
      | success         | false                                         |
      | message         | Validation failed                             |
      | errors.username | Username must be between 4 and 20 characters |
    And the response has no "data" field

  @M5-API-06
  Scenario: Reject a 1-character full name
    When Guest sends POST "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "J",
        "email": "j@example.com",
        "username": "jay_01",
        "password": "Jay@12345",
        "confirmPassword": "Jay@12345"
      }
      """
    Then the status code is 400
    And the response contains:
      | success         | false                                         |
      | message         | Validation failed                             |
      | errors.fullName | Full name must be between 2 and 50 characters |
    And the response has no "data" field

  @M5-API-07
  Scenario: Reject an email longer than 100 characters
    When Guest sends POST "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Mail Test",
        "email": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa@example.com",
        "username": "mail_01",
        "password": "Mail@1234",
        "confirmPassword": "Mail@1234"
      }
      """
    Then the status code is 400
    And the response contains:
      | success      | false                               |
      | message      | Validation failed                   |
      | errors.email | Email must not exceed 100 characters |
    And the response has no "data" field

  @M5-API-08
  Scenario: Reject a 21-character password
    When Guest sends POST "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Pass Test",
        "email": "pass@example.com",
        "username": "pass_01",
        "password": "Abcdefgh1234567890123",
        "confirmPassword": "Abcdefgh1234567890123"
      }
      """
    Then the status code is 400
    And the response contains:
      | success         | false                                        |
      | message         | Validation failed                            |
      | errors.password | Password must be between 8 and 20 characters |
    And the response has no "data" field

  @M5-API-09
  Scenario: Only the first broken rule is reported for a field
    When Guest sends POST "/api/client/public/auth/register" with body:
      """
      {
        "fullName": "Order Test",
        "email": "order@example.com",
        "username": "a!",
        "password": "Order@1234",
        "confirmPassword": "Order@1234"
      }
      """
    Then the status code is 400
    And the response contains:
      | success         | false                                         |
      | message         | Validation failed                             |
      | errors.username | Username must be between 4 and 20 characters |
    And the response has no "data" field

  @M5-API-10
  Scenario: Get the catalog with default settings
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name         | category  | price | quantity |
      | Peace Lily   | Succulent | 15.00 | 0        |
      | Aloe Vera    | Succulent | 8.50  | 3        |
      | Snake Plant  | Succulent | 12.50 | 10       |
      | Bamboo Palm  | Succulent | 20.00 | 8        |
      | Cactus Mix   | Succulent | 11.00 | 6        |
      | Daisy Fern   | Succulent | 9.00  | 7        |
      | Ficus Tree   | Succulent | 25.00 | 9        |
      | Ivy Creeper  | Succulent | 7.50  | 12       |
      | Jade Plant   | Succulent | 14.00 | 15       |
      | Money Tree   | Succulent | 18.00 | 6        |
      | Orchid Bloom | Succulent | 22.00 | 5        |
      | Rose Bush    | Succulent | 16.00 | 8        |
      | Tulip Bulb   | Succulent | 6.00  | 11       |
    When Guest sends catalog GET "/api/client/public/plants"
    Then the catalog API status code is 200
    And the catalog API response contains:
      | success            | true                          |
      | message            | Plants retrieved successfully |
      | data.page          | 1                             |
      | data.size          | 12                            |
      | data.totalElements | 13                            |
    And the catalog API returns 12 plants on this page sorted by name ascending
    And the catalog API plant "Aloe Vera" has:
      | stockStatus       | LOW_STOCK   |
      | stockLabel        | Only 3 left |
      | availableQuantity | 3           |
      | canBuy            | true        |
    And the catalog API plant "Peace Lily" has:
      | stockStatus       | OUT_OF_STOCK |
      | stockLabel        | Out of Stock |
      | availableQuantity | <hidden>     |
      | canBuy            | false        |
    And the catalog API plant "Snake Plant" has:
      | stockStatus       | IN_STOCK |
      | stockLabel        | In Stock |
      | availableQuantity | <hidden> |
      | canBuy            | true     |

  @M5-API-11
  Scenario: Search the catalog by partial name in different case
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Peace Lily  | Succulent | 15.00 | 5        |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Guest sends GET "/api/client/public/plants?search=LILY"
    Then the status code is 200
    And the response contains:
      | success               | true                          |
      | message               | Plants retrieved successfully |
      | data.content[0].name  | Peace Lily                    |
      | data.totalElements    | 1                             |

  @M5-API-12
  Scenario: Reject catalog page size above 100
    When Guest sends GET "/api/client/public/plants?size=101"
    Then the status code is 400
    And the response contains:
      | success | false                           |
      | message | Size must be between 1 and 100 |
    And the response has no "data" field

  @M5-API-13
  Scenario: Invalid token on a public API is treated as Guest
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price | quantity |
      | Snake Plant | Succulent | 12.50 | 10       |
    When Guest sends catalog GET "/api/client/public/plants" with invalid token "invalid.token.value"
    Then the catalog API status code is 200
    And the catalog API response contains:
      | success   | true                          |
      | message   | Plants retrieved successfully |
      | data.page | 1                             |
      | data.size | 12                            |

  @M5-API-14
  Scenario: Get details of a plant that does not exist
    When Guest sends GET "/api/client/public/plants/9999"
    Then the status code is 404
    And the response contains:
      | success | false           |
      | message | Plant not found |
    And the response has no "data" field

  @M5-API-15
  Scenario: Get categories for the catalog filter
    Given these categories exist:
      | name      | parent  |
      | Outdoor   |         |
      | Indoor    |         |
      | Roses     | Outdoor |
      | Succulent | Indoor  |
      | Palms     | Indoor  |
    When Guest sends catalog GET "/api/client/public/categories"
    Then the catalog API status code is 200
    And the catalog API response contains:
      | success | true                              |
      | message | Categories retrieved successfully |
    And the catalog API category "Indoor" has sub-categories:
      | Palms     |
      | Succulent |
    And the catalog API category "Outdoor" has sub-categories:
      | Roses |
