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

    func testFeatureFilenamesNormalizeAndDeduplicateInInputOrder() {
        let serializer = GherkinSerializer()
        let features = [
            Feature(id: UUID(), name: "Login"),
            Feature(id: UUID(), name: "Login!!"),
            Feature(id: UUID(), name: ""),
            Feature(id: UUID(), name: "../../"),
            Feature(id: UUID(), name: "Café / Sign in")
        ]

        XCTAssertEqual(
            serializer.featureFilenames(for: features),
            [
                "login.feature",
                "login_2.feature",
                "feature.feature",
                "feature_2.feature",
                "cafe-sign-in.feature"
            ]
        )
    }

    func testValidateFeatureReportsEmptyNamesEmptyStepsAndNoScenarios() {
        let featureID = UUID()
        let stepID = UUID()
        let feature = Feature(
            id: featureID,
            name: "",
            background: [Step(id: stepID, keyword: .Given, text: "", table: nil)]
        )

        let issues = GherkinSerializer().validate(feature)

        XCTAssertEqual(issues.map(\.identifier), [
            "feature.name.empty",
            "feature.scenarios.empty",
            "step.text.empty"
        ])
        XCTAssertEqual(issues.map(\.severity), [.error, .info, .warning])
        XCTAssertEqual(issues[2].location?.stepID, stepID)
        XCTAssertEqual(issues[0].location?.featureID, featureID)
    }

    func testValidateScenarioOutlineReportsHeaderAndPlaceholderRulesInOrder() {
        let featureID = UUID()
        let scenarioID = UUID()
        let feature = Feature(
            id: featureID,
            name: "Checkout",
            scenarios: [
                Scenario(
                    id: scenarioID,
                    name: "",
                    kind: .scenarioOutline,
                    steps: [
                        step(.Given, "pay with <card>"),
                        step(.Then, "result is <result>")
                    ],
                    examples: Table(
                        id: UUID(),
                        headers: ["", "card", "card", "extra"],
                        rows: [["visa", "visa", "ignored"]]
                    )
                )
            ]
        )

        let issues = GherkinSerializer().validate(feature)

        XCTAssertEqual(issues.map(\.identifier), [
            "scenario.name.empty",
            "scenario.examples.header.empty",
            "scenario.examples.header.duplicate",
            "scenario.examples.placeholder.missing",
            "scenario.examples.header.unused"
        ])
        XCTAssertEqual(issues.map(\.severity), [.error, .error, .error, .error, .warning])
        XCTAssertEqual(issues[1].location?.headerIndex, 0)
        XCTAssertEqual(issues[2].location?.headerIndex, 2)
        XCTAssertEqual(issues[4].location?.headerIndex, 3)
    }

    func testPlaceholderExtractionKeepsFirstAppearanceOrder() {
        let feature = Feature(
            id: UUID(),
            name: "Checkout",
            scenarios: [
                Scenario(
                    id: UUID(),
                    name: "Pay",
                    kind: .scenarioOutline,
                    steps: [
                        step(.Given, "first <beta>"),
                        step(.Then, "then <alpha> and <beta>")
                    ],
                    examples: Table(
                        id: UUID(),
                        headers: ["gamma"],
                        rows: [["value"]]
                    )
                )
            ]
        )

        let issues = GherkinSerializer().validate(feature)
        let missingPlaceholderMessages = issues.filter { $0.identifier == "scenario.examples.placeholder.missing" }.map(\.message)

        XCTAssertEqual(missingPlaceholderMessages, [
            "Example placeholder 'beta' is missing from headers.",
            "Example placeholder 'alpha' is missing from headers."
        ])
    }

    func testBlankExamplesRowsStillTriggerExamplesEmptyEvenWithHeaders() {
        let feature = Feature(
            id: UUID(),
            name: "Checkout",
            scenarios: [
                Scenario(
                    id: UUID(),
                    name: "Pay",
                    kind: .scenarioOutline,
                    steps: [step(.Given, "pay with <card>")],
                    examples: Table(
                        id: UUID(),
                        headers: ["card", "result"],
                        rows: [["", ""], ["   ", "\t"]]
                    )
                )
            ]
        )

        let issues = GherkinSerializer().validate(feature)

        XCTAssertTrue(issues.contains { $0.identifier == "scenario.examples.empty" && $0.severity == .error })
        XCTAssertFalse(issues.contains { $0.identifier == "scenario.examples.placeholder.missing" })
    }

    func testValidOutlineWithPopulatedRowDoesNotEmitExamplesEmpty() {
        let feature = Feature(
            id: UUID(),
            name: "Checkout",
            scenarios: [
                Scenario(
                    id: UUID(),
                    name: "Pay",
                    kind: .scenarioOutline,
                    steps: [step(.Given, "pay with <card>")],
                    examples: Table(
                        id: UUID(),
                        headers: ["card"],
                        rows: [["visa"]]
                    )
                )
            ]
        )

        let issues = GherkinSerializer().validate(feature)

        XCTAssertFalse(issues.contains { $0.identifier == "scenario.examples.empty" })
    }

    private func step(_ keyword: StepKeyword, _ text: String, table: Table? = nil) -> Step {
        Step(id: UUID(), keyword: keyword, text: text, table: table)
    }

    func testCheckoutGoldenFixture() {
        let feature = Feature(
            id: UUID(),
            name: "Checkout",
            description: "Customers pay.\nAcross two lines.",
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

        let expected = loadFixture("checkout.feature")
        XCTAssertEqual(GherkinSerializer().serialize(feature), expected)
    }

    func testLoginGoldenFixture() {
        let feature = Feature(
            id: UUID(),
            name: "User authentication",
            description: "Users can log in and out.",
            scenarios: [
                Scenario(
                    id: UUID(),
                    name: "Login with valid credentials",
                    steps: [
                        step(.Given, "user page is open"),
                        step(
                            .When,
                            "user enters username and password",
                            table: Table(
                                id: UUID(),
                                headers: ["username", "password"],
                                rows: [["alice", "secret"]]
                            )
                        ),
                        step(.And, "user clicks login"),
                        step(.Then, "dashboard is visible")
                    ]
                ),
                Scenario(
                    id: UUID(),
                    name: "Login fails with invalid password",
                    steps: [
                        step(.Given, "user page is open"),
                        step(
                            .When,
                            "user enters username and password",
                            table: Table(
                                id: UUID(),
                                headers: ["username", "password"],
                                rows: [["alice", "wrong"]]
                            )
                        ),
                        step(.And, "user clicks login"),
                        step(.Then, "error message appears")
                    ]
                )
            ]
        )

        let expected = loadFixture("login.feature")
        XCTAssertEqual(GherkinSerializer().serialize(feature), expected)
    }

    func testCalculationsGoldenFixture() {
        let feature = Feature(
            id: UUID(),
            name: "Basic calculations",
            description: "System performs arithmetic operations.",
            tags: ["math"],
            scenarios: [
                Scenario(
                    id: UUID(),
                    name: "Add two numbers",
                    tags: ["addition"],
                    kind: .scenarioOutline,
                    steps: [
                        step(.Given, "I have entered <a> into the calculator"),
                        step(.And, "I have entered <b> into the calculator"),
                        step(.When, "I press add"),
                        step(.Then, "the result should be <result> on the screen")
                    ],
                    examples: Table(
                        id: UUID(),
                        headers: ["a", "b", "result"],
                        rows: [
                            ["1", "1", "2"],
                            ["2", "2", "4"],
                            ["0", "5", "5"]
                        ]
                    )
                )
            ]
        )

        let expected = loadFixture("calculations.feature")
        XCTAssertEqual(GherkinSerializer().serialize(feature), expected)
    }

    private func loadFixture(_ name: String) -> String {
        let testBundle = Bundle(for: GherkinSerializerTests.self)
        guard let fixtureURL = testBundle.url(forResource: name, withExtension: nil) else {
            XCTFail("Fixture file not found: \(name)")
            return ""
        }
        do {
            return try String(contentsOf: fixtureURL, encoding: .utf8)
        } catch {
            XCTFail("Failed to load fixture: \(error)")
            return ""
        }
    }
}
