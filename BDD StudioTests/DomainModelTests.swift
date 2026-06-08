import Foundation
import XCTest
@testable import BDD_Studio

final class DomainModelTests: XCTestCase {
    func testWorkspaceRoundTripsThroughCodable() throws {
        let workspace = Workspace(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            features: [
                Feature(
                    id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
                    name: "Checkout",
                    scenarios: [
                        Scenario(
                            id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
                            name: "Pay with card",
                            kind: .scenarioOutline,
                            steps: [
                                Step(
                                    id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
                                    keyword: .Given,
                                    text: "a shopper has items in the cart",
                                    table: Table(
                                        id: UUID(uuidString: "00000000-0000-0000-0000-000000000005")!,
                                        rows: [["sku", "qty"], ["ABC-123", "2"]]
                                    )
                                ),
                                Step(
                                    id: UUID(uuidString: "00000000-0000-0000-0000-000000000006")!,
                                    keyword: .Then,
                                    text: "the order is confirmed",
                                    table: nil
                                )
                            ]
                        )
                    ]
                )
            ],
            preferences: Preferences(id: "preferences")
        )

        let data = try JSONEncoder().encode(workspace)
        let decoded = try JSONDecoder().decode(Workspace.self, from: data)

        XCTAssertEqual(decoded, workspace)
    }

    func testScenarioKindRawValuesMatchTaskContract() {
        XCTAssertEqual(ScenarioKind.scenario.rawValue, "scenario")
        XCTAssertEqual(ScenarioKind.scenarioOutline.rawValue, "scenarioOutline")
    }

    func testStepKeywordRawValuesMatchTaskContract() {
        XCTAssertEqual(StepKeyword.allCases.map(\.rawValue), ["Given", "When", "Then", "And", "But"])
    }
}
