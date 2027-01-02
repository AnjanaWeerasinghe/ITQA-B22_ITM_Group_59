@M4 @API
Feature: User management API access rules

  @M4-API-01
  Scenario: List Client users
    Given M4 API client "nimal_06" is registered
    When M4 API Admin sends GET to "/api/admin/users"
    Then M4 API response status is 200
    And M4 API response field "message" equals "Users retrieved successfully"
    And M4 API response field "data.totalElements" equals "2"
    And M4 API response field "data.content[0].username" equals "nimal_06"
    And M4 API response field "data.content[0].role" equals "CLIENT"
    And M4 API response field "data.content[1].username" equals "user"

  @M4-API-02
  Scenario: Filter Client users by INACTIVE status
    Given M4 API client "nimal_06" is registered
    And M4 API client "kamal_01" is registered
    And M4 API client "kamal_01" is inactive
    When M4 API Admin sends GET to "/api/admin/users?status=INACTIVE"
    Then M4 API response status is 200
    And M4 API response field "data.totalElements" equals "1"
    And M4 API response field "data.content[0].username" equals "kamal_01"
    And M4 API response field "data.content[0].status" equals "INACTIVE"

  @M4-API-03
  Scenario: Reject an invalid status filter
    When M4 API Admin sends GET to "/api/admin/users?status=BLOCKED"
    Then M4 API response status is 400
    And M4 API response field "message" equals "Invalid value for parameter 'status'"
    And M4 API response has no "data" field

  @M4-API-04
  Scenario: Deactivate an Active Client
    Given M4 API client "nimal_06" is registered
    When M4 API Admin deactivates client "nimal_06"
    Then M4 API response status is 200
    And M4 API response field "message" equals "User deactivated successfully."
    And M4 API response id matches registered client "nimal_06"
    And M4 API response field "data.status" equals "INACTIVE"

  @M4-API-05
  Scenario: Reject deactivating an already Inactive Client
    Given M4 API client "kamal_01" is registered
    And M4 API client "kamal_01" is inactive
    When M4 API Admin deactivates client "kamal_01"
    Then M4 API response status is 409
    And M4 API response field "message" equals "User is already inactive"
    And M4 API response has no "data" field

  @M4-API-06
  Scenario: Activate an Inactive Client
    Given M4 API client "kamal_01" is registered
    And M4 API client "kamal_01" is inactive
    When M4 API Admin activates client "kamal_01"
    Then M4 API response status is 200
    And M4 API response field "message" equals "User activated successfully."
    And M4 API response id matches registered client "kamal_01"
    And M4 API response field "data.status" equals "ACTIVE"

  @M4-API-07
  Scenario: Reject activating an already Active Client
    When M4 API Admin activates the seeded Client "user"
    Then M4 API response status is 409
    And M4 API response field "message" equals "User is already active"
    And M4 API response has no "data" field

  @M4-API-08
  Scenario: Reject deactivating the Admin account
    When M4 API Admin tries to deactivate the Admin account
    Then M4 API response status is 404
    And M4 API response field "message" equals "User not found"
    And M4 API response has no "data" field

  @M4-API-09
  Scenario: Reject activating a user ID that does not exist
    When M4 API Admin activates user ID 9999
    Then M4 API response status is 404
    And M4 API response field "message" equals "User not found"
    And M4 API response has no "data" field

  @M4-API-10
  Scenario: Reject a deactivated Client's existing token
    Given M4 API client "nimal_06" logs in and is deactivated
    When M4 API saved client token sends GET to "/api/client/me"
    Then M4 API response status is 401
    And M4 API response field "message" equals "Your account is inactive. Please contact support."
    And M4 API response has no "data" field

  @M4-API-11
  Scenario: Keep an old token invalid after reactivation
    Given M4 API client "nimal_06" logs in, is deactivated, and reactivated
    When M4 API saved client token sends GET to "/api/client/me"
    Then M4 API response status is 401
    And M4 API response field "message" equals "Invalid or expired token"
    And M4 API response has no "data" field

  @M4-API-12
  Scenario: Reject user deactivation with a Client token
    Given M4 API client "nimal_06" is registered
    When M4 API Client token attempts to deactivate client "nimal_06"
    Then M4 API response status is 403
    And M4 API response field "message" equals "You do not have permission to access this resource"
    And M4 API response has no "data" field

  @M4-API-13
  Scenario: Reject Admin API with an invalid token
    When M4 API request with an invalid token sends GET to "/api/admin/users"
    Then M4 API response status is 401
    And M4 API response field "message" equals "Invalid or expired token"
    And M4 API response has no "data" field

  @M4-API-14
  Scenario: Reject DELETE for a Client user
    When M4 API Admin sends DELETE for the seeded Client "user"
    Then M4 API response status is 404
    And M4 API response field "message" equals "Resource not found"
    And M4 API response has no "data" field

  @M4-API-15
  Scenario: Reject a non-JSON category request body
    When M4 API Admin sends a non-JSON POST to "/api/admin/categories"
    Then M4 API response status is 415
    And M4 API response field "message" equals "Content-Type must be application/json"
    And M4 API response has no "data" field
