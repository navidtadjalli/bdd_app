import XCTest

final class MainWindowTests: XCTestCase {
    func testWindowUsesDocumentedInitialSize() {
        let app = launch(with: "--ui-testing-empty")
        let window = app.windows.firstMatch

        XCTAssertTrue(window.waitForExistence(timeout: 3))
        XCTAssertEqual(window.frame.width, 1180, accuracy: 40)
        XCTAssertEqual(window.frame.height, 760, accuracy: 40)
        XCTAssertTrue(app.staticTexts["No features"].exists)
    }

    func testSidebarRendersGroupsCountsSelectionAndCollapse() {
        let app = launch(with: "--ui-testing-sample", workspace: Self.sampleWorkspace)
        let checkoutID = "10000000-0000-0000-0000-000000000001".uppercased()
        let cartID = "10000000-0000-0000-0000-000000000002".uppercased()

        XCTAssertTrue(app.descendants(matching: .any)["main-sidebar"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.descendants(matching: .any)["main-sidebar"].frame.width, 264, accuracy: 2)
        XCTAssertTrue(app.buttons["feature-\(checkoutID)"].exists)
        XCTAssertTrue(app.staticTexts["feature-count-\(checkoutID)"].exists)
        let selectedScenario = app.buttons["scenario-\(cartID)"]
        XCTAssertEqual(selectedScenario.value as? String, "Selected")
        selectedScenario.hover()
        XCTAssertTrue(selectedScenario.exists)

        app.buttons["feature-toggle-\(checkoutID)"].click()
        XCTAssertTrue(selectedScenario.waitForNonExistence(timeout: 2))
    }

    func testEmptyWorkspaceShowsSidebarAndDetailStates() {
        let app = launch(with: "--ui-testing-empty")

        XCTAssertTrue(app.descendants(matching: .any)["empty-sidebar"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.descendants(matching: .any)["empty-detail"].exists)
    }

    private func launch(with argument: String, workspace: String? = nil) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [argument]
        app.launchEnvironment["BDD_STUDIO_UI_WORKSPACE"] = workspace
        app.launch()
        return app
    }

    private static let sampleWorkspace = """
    {
      "id":"00000000-0000-0000-0000-000000000001",
      "features":[{
        "id":"10000000-0000-0000-0000-000000000001",
        "name":"A very long checkout feature name that truncates",
        "scenarios":[
          {"id":"10000000-0000-0000-0000-000000000002","name":"Review cart","kind":"scenario"},
          {"id":"10000000-0000-0000-0000-000000000003","name":"Complete payment","kind":"scenarioOutline"}
        ]
      },{
        "id":"20000000-0000-0000-0000-000000000001",
        "name":"Login",
        "scenarios":[]
      }],
      "preferences":{
        "id":"preferences",
        "navigation":{
          "expandedFeatureIDs":[],
          "expandedScenarioIDs":[],
          "selection":{
            "featureID":"10000000-0000-0000-0000-000000000001",
            "scenarioID":"10000000-0000-0000-0000-000000000002"
          }
        }
      }
    }
    """
}
