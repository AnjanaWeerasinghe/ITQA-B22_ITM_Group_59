@smoke
Feature: Setup check
  Run this first on a new computer. If both pass, your setup is correct.

  @API
  Scenario: The app and its database are running
    When Guest sends GET "/api/health"
    Then the status code is 200
    And the response contains:
      | data.status   | UP |
      | data.database | UP |

  @UI
  Scenario: Chrome opens and the Admin can log in
    Given admin is logged in to the Admin App
    Then I am on the page "/admin/dashboard"
