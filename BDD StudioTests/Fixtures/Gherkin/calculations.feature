@math
Feature: Basic calculations
  System performs arithmetic operations.

  @addition
  Scenario Outline: Add two numbers
    Given I have entered <a> into the calculator
    And I have entered <b> into the calculator
    When I press add
    Then the result should be <result> on the screen

    Examples:
      | a | b | result |
      | 1 | 1 | 2      |
      | 2 | 2 | 4      |
      | 0 | 5 | 5      |
