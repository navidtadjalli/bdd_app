import Foundation
import XCTest
@testable import BDD_Studio

final class DomainModelTests: XCTestCase {
    func testWorkspaceRoundTripsWithSchemaAndOrderedNestedPayloads() throws {
        let workspace = Workspace(
            id: uuid("00000000-0000-0000-0000-000000000001"),
            features: [
                Feature(
                    id: uuid("00000000-0000-0000-0000-000000000002"),
                    name: "Checkout",
                    description: "Customers pay for items already in the basket.",
                    tags: ["payments", "smoke"],
                    background: [
                        Step(
                            id: uuid("00000000-0000-0000-0000-000000000003"),
                            keyword: .Given,
                            text: "the catalog is loaded",
                            table: nil
                        ),
                        Step(
                            id: uuid("00000000-0000-0000-0000-000000000004"),
                            keyword: .And,
                            text: "a shopper has a saved cart",
                            table: nil
                        )
                    ],
                    scenarios: [
                        Scenario(
                            id: uuid("00000000-0000-0000-0000-000000000005"),
                            name: "Pay with card",
                            tags: ["critical", "card"],
                            kind: .scenarioOutline,
                            steps: [
                                Step(
                                    id: uuid("00000000-0000-0000-0000-000000000006"),
                                    keyword: .Given,
                                    text: "the shopper reviews these items:",
                                    table: Table(
                                        id: uuid("00000000-0000-0000-0000-000000000007"),
                                        headers: ["sku", "qty"],
                                        rows: [["ABC-123", "2"], ["XYZ-999", "1"]]
                                    )
                                ),
                                Step(
                                    id: uuid("00000000-0000-0000-0000-000000000008"),
                                    keyword: .When,
                                    text: "they pay with <card>",
                                    table: nil
                                ),
                                Step(
                                    id: uuid("00000000-0000-0000-0000-000000000009"),
                                    keyword: .Then,
                                    text: "the payment is <result>",
                                    table: nil
                                )
                            ],
                            examples: Table(
                                id: uuid("00000000-0000-0000-0000-000000000010"),
                                headers: ["card", "result"],
                                rows: [["visa", "approved"], ["expired", "declined"]]
                            )
                        ),
                        Scenario(
                            id: uuid("00000000-0000-0000-0000-000000000011"),
                            name: "Saved card receipt",
                            tags: ["receipt"],
                            kind: .scenario,
                            steps: [
                                Step(
                                    id: uuid("00000000-0000-0000-0000-000000000012"),
                                    keyword: .Given,
                                    text: "a saved card is on file",
                                    table: nil
                                ),
                                Step(
                                    id: uuid("00000000-0000-0000-0000-000000000013"),
                                    keyword: .When,
                                    text: "the shopper completes the order",
                                    table: nil
                                ),
                                Step(
                                    id: uuid("00000000-0000-0000-0000-000000000014"),
                                    keyword: .Then,
                                    text: "a receipt is emailed",
                                    table: nil
                                )
                            ],
                            examples: Table(
                                id: uuid("00000000-0000-0000-0000-000000000015"),
                                headers: ["preserved", "storage"],
                                rows: [["still", "here"]]
                            )
                        )
                    ]
                ),
                Feature(
                    id: uuid("00000000-0000-0000-0000-000000000016"),
                    name: "Refunds",
                    description: "",
                    tags: ["regression"],
                    background: [],
                    scenarios: []
                )
            ],
            preferences: Preferences(id: "preferences")
        )

        let data = try JSONEncoder().encode(workspace)
        let decoded = try JSONDecoder().decode(Workspace.self, from: data)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let checkoutStepTable = try XCTUnwrap(decoded.features[0].scenarios[0].steps[0].table)

        XCTAssertEqual(object["schemaVersion"] as? Int, Workspace.currentSchemaVersion)
        XCTAssertEqual(decoded, workspace)
        XCTAssertEqual(decoded.features.map(\.name), ["Checkout", "Refunds"])
        XCTAssertEqual(decoded.features[0].tags, ["payments", "smoke"])
        XCTAssertEqual(decoded.features[0].background.map(\.keyword), [.Given, .And])
        XCTAssertEqual(decoded.features[0].scenarios.map(\.name), ["Pay with card", "Saved card receipt"])
        XCTAssertEqual(checkoutStepTable.headers, ["sku", "qty"])
        XCTAssertEqual(checkoutStepTable.rows, [["ABC-123", "2"], ["XYZ-999", "1"]])
        XCTAssertEqual(decoded.features[0].scenarios[0].examples.headers, ["card", "result"])
        XCTAssertEqual(decoded.features[0].scenarios[0].examples.rows, [["visa", "approved"], ["expired", "declined"]])
        XCTAssertEqual(decoded.features[0].scenarios[1].examples.headers, ["preserved", "storage"])
        XCTAssertEqual(decoded.features[0].scenarios[1].examples.rows, [["still", "here"]])
    }

    func testLegacyPayloadDecodesWithDefaultsAndLegacyTableRows() throws {
        let data = Data(
            """
            {
              "id": "00000000-0000-0000-0000-000000000021",
              "features": [
                {
                  "id": "00000000-0000-0000-0000-000000000022",
                  "name": "Legacy checkout",
                  "scenarios": [
                    {
                      "id": "00000000-0000-0000-0000-000000000023",
                      "name": "Legacy scenario",
                      "kind": "scenario",
                      "steps": [
                        {
                          "id": "00000000-0000-0000-0000-000000000024",
                          "keyword": "Given",
                          "text": "legacy rows exist",
                          "table": {
                            "id": "00000000-0000-0000-0000-000000000025",
                            "rows": [["name", "value"], ["plan", "gold"]]
                          }
                        }
                      ]
                    }
                  ]
                }
              ],
              "preferences": { "id": "preferences" }
            }
            """.utf8
        )

        let workspace = try JSONDecoder().decode(Workspace.self, from: data)
        let table = try XCTUnwrap(workspace.features[0].scenarios[0].steps[0].table)

        XCTAssertEqual(workspace.schemaVersion, Workspace.currentSchemaVersion)
        XCTAssertEqual(workspace.features[0].description, "")
        XCTAssertEqual(workspace.features[0].tags, [])
        XCTAssertEqual(workspace.features[0].background, [])
        XCTAssertEqual(workspace.features[0].scenarios[0].tags, [])
        XCTAssertEqual(workspace.features[0].scenarios[0].examples.headers, ["param", "value"])
        XCTAssertEqual(workspace.features[0].scenarios[0].examples.rows, [["", ""]])
        XCTAssertEqual(table.headers, ["name", "value"])
        XCTAssertEqual(table.rows, [["plan", "gold"]])
    }

    func testTablePreservesEmptyShapesAndIdsThroughCodable() throws {
        let tables = [
            Table(
                id: uuid("00000000-0000-0000-0000-000000000051"),
                headers: [],
                rows: []
            ),
            Table(
                id: uuid("00000000-0000-0000-0000-000000000052"),
                headers: [],
                rows: [[]]
            ),
            Table(
                id: uuid("00000000-0000-0000-0000-000000000053"),
                headers: ["", "name", ""],
                rows: [
                    ["", "", ""],
                    [],
                    ["alpha", "", "omega"]
                ]
            )
        ]

        for table in tables {
            let data = try JSONEncoder().encode(table)
            let decoded = try JSONDecoder().decode(Table.self, from: data)

            XCTAssertEqual(decoded.id, table.id)
            XCTAssertEqual(decoded.headers, table.headers)
            XCTAssertEqual(decoded.rows, table.rows)
            XCTAssertEqual(decoded, table)
        }
    }

    func testTableEqualityUsesIDsAndPayloadFields() {
        let base = Table(
            id: uuid("00000000-0000-0000-0000-000000000061"),
            headers: ["customer", "status"],
            rows: [["alice", "ready"]]
        )

        XCTAssertEqual(
            base,
            Table(
                id: uuid("00000000-0000-0000-0000-000000000061"),
                headers: ["customer", "status"],
                rows: [["alice", "ready"]]
            )
        )
        XCTAssertNotEqual(
            base,
            Table(
                id: uuid("00000000-0000-0000-0000-000000000062"),
                headers: ["customer", "status"],
                rows: [["alice", "ready"]]
            )
        )
        XCTAssertNotEqual(
            base,
            Table(
                id: uuid("00000000-0000-0000-0000-000000000061"),
                headers: ["customer", ""],
                rows: [["alice", "ready"]]
            )
        )
        XCTAssertNotEqual(
            base,
            Table(
                id: uuid("00000000-0000-0000-0000-000000000061"),
                headers: ["customer", "status"],
                rows: [["alice", "done"]]
            )
        )
    }

    func testNewFeatureDefaultsMatchEditorStartState() {
        let feature = Feature.newFeature(idGenerator: makeIDGenerator([
            uuid("00000000-0000-0000-0000-000000000031")
        ]))

        XCTAssertEqual(feature.id, uuid("00000000-0000-0000-0000-000000000031"))
        XCTAssertEqual(feature.name, "New feature")
        XCTAssertEqual(feature.description, "")
        XCTAssertEqual(feature.tags, [])
        XCTAssertEqual(feature.background, [])
        XCTAssertEqual(feature.scenarios, [])
    }

    func testNewScenarioDefaultsMatchEditorStartState() {
        let scenario = Scenario.newScenario(idGenerator: makeIDGenerator([
            uuid("00000000-0000-0000-0000-000000000041"),
            uuid("00000000-0000-0000-0000-000000000042"),
            uuid("00000000-0000-0000-0000-000000000043"),
            uuid("00000000-0000-0000-0000-000000000044"),
            uuid("00000000-0000-0000-0000-000000000045")
        ]))

        XCTAssertEqual(scenario.id, uuid("00000000-0000-0000-0000-000000000041"))
        XCTAssertEqual(scenario.name, "New scenario")
        XCTAssertEqual(scenario.tags, [])
        XCTAssertEqual(scenario.kind, .scenario)
        XCTAssertEqual(scenario.steps.map(\.id), [
            uuid("00000000-0000-0000-0000-000000000042"),
            uuid("00000000-0000-0000-0000-000000000043"),
            uuid("00000000-0000-0000-0000-000000000044")
        ])
        XCTAssertEqual(scenario.steps.map(\.keyword), [.Given, .When, .Then])
        XCTAssertEqual(scenario.steps.map(\.text), ["", "", ""])
        XCTAssertEqual(scenario.examples.id, uuid("00000000-0000-0000-0000-000000000045"))
        XCTAssertEqual(scenario.examples.headers, ["param", "value"])
        XCTAssertEqual(scenario.examples.rows, [["", ""]])
    }

    private func uuid(_ value: String) -> UUID {
        UUID(uuidString: value)!
    }

    private func makeIDGenerator(_ ids: [UUID]) -> () -> UUID {
        var iterator = ids.makeIterator()
        return {
            guard let id = iterator.next() else {
                XCTFail("Ran out of deterministic UUIDs")
                return UUID(uuidString: "FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFF")!
            }
            return id
        }
    }
}
