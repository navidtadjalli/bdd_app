@payments @smoke
Feature: Checkout
  Customers pay.
  Across two lines.

  Background:
    Given catalog loaded
    And shopper exists

  @fast
  Scenario: Pay immediately
    Given cart has items
      | sku  | qty |
      | A    | 2   |
      | LONG |     |
    When payment starts
    Then receipt appears

  @cards @critical
  Scenario Outline: Pay by card
    Given card is <card>
    But card is not blocked
    Then result is <result>

    Examples:
      | card | result   |
      | visa | approved |
      |      | declined |
