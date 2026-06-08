Feature: User authentication
  Users can log in and out.

  Scenario: Login with valid credentials
    Given user page is open
    When user enters username and password
      | username | password |
      | alice    | secret   |
    And user clicks login
    Then dashboard is visible

  Scenario: Login fails with invalid password
    Given user page is open
    When user enters username and password
      | username | password |
      | alice    | wrong    |
    And user clicks login
    Then error message appears
