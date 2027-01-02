@M4 @UI
Feature: User management UI access and pagination

  @M4-UI-14
  Scenario: Client App session does not give access to the Admin App
    Given "user" is logged in to the Client App
    When I open "/admin/dashboard"
    Then I am on the page "/admin/login"

  @M4-UI-15
  Scenario: User list pagination
    Given client "page_01" is registered
    And client "page_02" is registered
    And client "page_03" is registered
    And client "page_04" is registered
    And client "page_05" is registered
    And client "page_06" is registered
    And client "page_07" is registered
    And client "page_08" is registered
    And client "page_09" is registered
    And client "page_10" is registered
    And admin is logged in to the Admin App
    When I open "/admin/users"
    Then the list summary is "Showing 1–10 of 11 users"
    When I go to page 2
    Then the list summary is "Showing 11 of 11 users"
