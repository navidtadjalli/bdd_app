import Foundation
import XCTest
@testable import BDD_Studio

final class GherkinSerializerTests: XCTestCase {
    func testSerializesEverySupportedConstructExactly() {
        let feature = Feature(
            id: UUID(),
            name: "Checkout",
            description: "  Customers pay.\n  Across two lines.  ",
            tags: ["payments", "smoke"],
            background: [
                step(.Given, "catalog loaded"),
                step(.And, "shopper exists")
            ],
            scenarios: [
                Scenario(
                    id: UUID(),
                    name: "Pay immediately",
                    tags: ["fast"],
                    steps: [
                        step(
                            .Given,
                            "cart has items",
                            table: Table(
                                id: UUID(),
                                headers: ["sku", "qty"],
                                rows: [["A", "2"], ["LONG", ""]]
                            )
                        ),
                        step(.When, "payment starts"),
                        step(.Then, "receipt appears")
                    ]
                ),
                Scenario(
                    id: UUID(),
                    name: "Pay by card",
                    tags: ["cards", "critical"],
                    kind: .scenarioOutline,
                    steps: [
                        step(.Given, "card is <card>"),
                        step(.But, "card is not blocked"),
                        step(.Then, "result is <result>")
                    ],
                    examples: Table(
                        id: UUID(),
                        headers: ["card", "result"],
                        rows: [["visa", "approved"], ["", "declined"]]
                    )
                )
            ]
        )

        XCTAssertEqual(
            GherkinSerializer().serialize(feature),
            """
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

            """
        )
    }

    func testPreservesEmptyAndRaggedTableRowsWithRawValues() {
        let feature = Feature(
            id: UUID(),
            name: "",
            scenarios: [
                Scenario(
                    id: UUID(),
                    name: "",
                    steps: [
                        step(
                            .Given,
                            "",
                            table: Table(
                                id: UUID(),
                                headers: ["a", "bb"],
                                rows: [
                                    [],
                                    ["", ""],
                                    ["long", "x"],
                                    ["raw|value"],
                                    ["wide", "y", "tail"]
                                ]
                            )
                        )
                    ]
                )
            ]
        )

        XCTAssertEqual(
            GherkinSerializer().serialize(feature),
            "Feature: \n\n  Scenario: \n    Given \n      | a         | bb |      |\n      |           |    |      |\n      |           |    |      |\n      | long      | x  |      |\n      | raw|value |    |      |\n      | wide      | y  | tail |\n"
        )
    }

    func testRepeatedSerializationIsDeterministicWithOneFinalNewline() {
        let feature = Feature(id: UUID(), name: "Stable")
        let serializer = GherkinSerializer()
        let first = serializer.serialize(feature)

        XCTAssertEqual(first, "Feature: Stable\n")
        XCTAssertEqual(serializer.serialize(feature), first)
        XCTAssertTrue(first.hasSuffix("\n"))
        XCTAssertFalse(first.hasSuffix("\n\n"))
    }

    private func step(_ keyword: StepKeyword, _ text: String, table: Table? = nil) -> Step {
        Step(id: UUID(), keyword: keyword, text: text, table: table)
    }
}
