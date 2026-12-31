@M1 @API
Feature: M1 Category Management - Admin API

  @M1-API-01
  Scenario: Create a main category
    When Admin sends POST "/api/admin/categories" with body:
      """
      {"name": "Indoor", "parentId": null}
      """
    Then the status code is 201
    And the response contains:
      | success         | true                          |
      | message         | Category created successfully |
      | data.name       | Indoor                        |
      | data.parentId   | null                          |
      | data.parentName | null                          |
    And the response has no "errors" field

  @M1-API-02
  Scenario: Create a sub-category under a main category
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
    When Admin sends POST "/api/admin/categories" with body:
      """
      {"name": "Succulent", "parentId": 1}
      """
    Then the status code is 201
    And the response contains:
      | success         | true                          |
      | message         | Category created successfully |
      | data.name       | Succulent                     |
      | data.parentId   | 1                             |
      | data.parentName | Indoor                        |
    And the response has no "errors" field

  @M1-API-03
  Scenario: Create category with a 3-character name (minimum)
    When Admin sends POST "/api/admin/categories" with body:
      """
      {"name": "Ivy", "parentId": null}
      """
    Then the status code is 201
    And the response contains:
      | success   | true                          |
      | message   | Category created successfully |
      | data.name | Ivy                           |
    And the response has no "errors" field

  @M1-API-04
  Scenario: Create category with a 10-character name (maximum)
    When Admin sends POST "/api/admin/categories" with body:
      """
      {"name": "Bonsai Mix", "parentId": null}
      """
    Then the status code is 201
    And the response contains:
      | success   | true                          |
      | message   | Category created successfully |
      | data.name | Bonsai Mix                    |
    And the response has no "errors" field

  @M1-API-05
  Scenario: Reject category with an 11-character name (above maximum)
    When Admin sends POST "/api/admin/categories" with body:
      """
      {"name": "Bonsai Mixx", "parentId": null}
      """
    Then the status code is 400
    And the response contains:
      | success     | false                                             |
      | message     | Validation failed                                 |
      | errors.name | Category name must be between 3 and 10 characters |
    And the response has no "data" field
    And the number of categories is 0

  @M1-API-06
  Scenario: Reject duplicate main category name in different case
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
    When Admin sends POST "/api/admin/categories" with body:
      """
      {"name": "indoor", "parentId": null}
      """
    Then the status code is 409
    And the response contains:
      | success     | false                        |
      | message     | Validation failed            |
      | errors.name | Category name already exists |
    And the response has no "data" field
    And the number of categories is 1

  @M1-API-07
  Scenario: Allow the same sub-category name under a different parent
    Given these categories exist:
      | name    | parent |
      | Indoor  |        |
      | Outdoor |        |
      | Palms   | Indoor |
    When Admin sends POST "/api/admin/categories" with body:
      """
      {"name": "Palms", "parentId": 2}
      """
    Then the status code is 201
    And the response contains:
      | success         | true                          |
      | message         | Category created successfully |
      | data.name       | Palms                         |
      | data.parentId   | 2                             |
      | data.parentName | Outdoor                       |
    And the response has no "errors" field

  @M1-API-08
  Scenario: Reject category whose parent does not exist
    When Admin sends POST "/api/admin/categories" with body:
      """
      {"name": "Ferns", "parentId": 9999}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                     |
      | message         | Validation failed         |
      | errors.parentId | Parent category not found |
    And the response has no "data" field
    And the number of categories is 0

  @M1-API-09
  Scenario: Reject category whose parent is a sub-category
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When Admin sends POST "/api/admin/categories" with body:
      """
      {"name": "Aloe", "parentId": 3}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                                   |
      | message         | Validation failed                       |
      | errors.parentId | Parent category must be a main category |
    And the response has no "data" field
    And the number of categories is 3

  @M1-API-10
  Scenario: Reject making a category its own parent
    Given these categories exist:
      | name   | parent |
      | Indoor |        |
    When Admin sends PUT "/api/admin/categories/1" with body:
      """
      {"name": "Indoor", "parentId": 1}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                               |
      | message         | Validation failed                   |
      | errors.parentId | A category cannot be its own parent |
    And the response has no "data" field
    When Admin sends GET "/api/admin/categories/1"
    Then the response contains:
      | data.name     | Indoor |
      | data.parentId | null   |

  @M1-API-11
  Scenario: Reject moving a main category with sub-categories under another category
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    When Admin sends PUT "/api/admin/categories/1" with body:
      """
      {"name": "Indoor", "parentId": 2}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                                                               |
      | message         | Validation failed                                                   |
      | errors.parentId | A category with sub-categories cannot be moved under another category |
    And the response has no "data" field
    When Admin sends GET "/api/admin/categories/1"
    Then the response contains:
      | data.name     | Indoor |
      | data.parentId | null   |

  @M1-API-12
  Scenario: Reject turning a sub-category with plants into a main category
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price  | quantity |
      | Snake Plant | Succulent | 150.00 | 10       |
      | Aloe Vera   | Succulent | 200.00 | 10       |
    When Admin sends PUT "/api/admin/categories/3" with body:
      """
      {"name": "Succulent", "parentId": null}
      """
    Then the status code is 400
    And the response contains:
      | success         | false                                          |
      | message         | Validation failed                              |
      | errors.parentId | A category with plants must stay a sub-category |
    And the response has no "data" field
    When Admin sends GET "/api/admin/categories/3"
    Then the response contains:
      | data.parentId   | 1      |
      | data.parentName | Indoor |

  @M1-API-13
  Scenario: Reject deleting a sub-category that has plants
    Given these categories exist:
      | name      | parent |
      | Indoor    |        |
      | Outdoor   |        |
      | Succulent | Indoor |
    And these plants exist:
      | name        | category  | price  | quantity |
      | Snake Plant | Succulent | 150.00 | 10       |
      | Aloe Vera   | Succulent | 200.00 | 10       |
    When Admin sends DELETE "/api/admin/categories/3"
    Then the status code is 409
    And the response contains:
      | success | false                                                |
      | message | Category cannot be deleted because it has 2 plants. |
    And the response has no "data" field
    When Admin sends GET "/api/admin/categories/3"
    Then the status code is 200
    And the response contains:
      | data.name | Succulent |

  @M1-API-14
  Scenario: Reject category list with an invalid sortBy value
    When Admin sends GET "/api/admin/categories?sortBy=description"
    Then the status code is 400
    And the response contains:
      | success | false                                            |
      | message | Invalid sortBy value. Allowed: id, name, parent |
    And the response has no "data" field

  @M1-API-15
  Scenario: Reject creating a category with a Client token
    When Client sends POST "/api/admin/categories" with body:
      """
      {"name": "Orchids", "parentId": null}
      """
    Then the status code is 403
    And the response contains:
      | success | false                                                |
      | message | You do not have permission to access this resource |
    And the response has no "data" field
    And the number of categories is 0
