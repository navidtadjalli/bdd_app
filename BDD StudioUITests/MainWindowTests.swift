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
        let newFeature = app.menuBars.menuItems["New Feature"]

        XCTAssertTrue(app.descendants(matching: .any)["main-window-shell"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.descendants(matching: .any)["empty-sidebar"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.descendants(matching: .any)["empty-detail"].waitForExistence(timeout: 3))
        XCTAssertTrue(newFeature.waitForExistence(timeout: 3))
        XCTAssertTrue(newFeature.isEnabled)
    }

    func testSidebarNavigationAcrossFeaturesAndScenarios() {
        let app = launch(with: "--ui-testing-sample", workspace: Self.sampleWorkspace)
        let checkoutID = "10000000-0000-0000-0000-000000000001".uppercased()
        let paymentID = "10000000-0000-0000-0000-000000000003".uppercased()
        let loginID = "20000000-0000-0000-0000-000000000001".uppercased()
        let breadcrumbs = app.descendants(matching: .any)["toolbar-breadcrumbs"]

        XCTAssertTrue(breadcrumbs.waitForExistence(timeout: 3))

        app.buttons["feature-\(loginID)"].click()
        XCTAssertEqual(breadcrumbs.label, "Login")
        XCTAssertEqual(app.descendants(matching: .any)["selected-detail"].label, "Login")

        app.buttons["feature-\(checkoutID)"].click()
        XCTAssertTrue(breadcrumbs.label.contains("A very long checkout feature name"))

        app.buttons["scenario-\(paymentID)"].click()
        XCTAssertTrue(breadcrumbs.label.contains("Complete payment"))
        XCTAssertEqual(app.descendants(matching: .any)["selected-detail"].label, "Complete payment")
    }

    func testToolbarShowsBreadcrumbsAndExport() {
        let app = launch(with: "--ui-testing-sample", workspace: Self.sampleWorkspace)

        let breadcrumbs = app.descendants(matching: .any)["toolbar-breadcrumbs"]
        XCTAssertTrue(breadcrumbs.waitForExistence(timeout: 3))
        XCTAssertTrue(breadcrumbs.label.contains("Review cart"))
        XCTAssertTrue(app.descendants(matching: .any)["toolbar-export"].exists)
    }

    func testCreateAndDeleteKeepValidSelection() {
        let app = launch(with: "--ui-testing-sample", workspace: Self.sampleWorkspace)
        let breadcrumbs = app.descendants(matching: .any)["toolbar-breadcrumbs"]
        XCTAssertTrue(breadcrumbs.waitForExistence(timeout: 3))

        app.menuBars.menuItems["New Feature"].click()
        XCTAssertTrue(breadcrumbs.label.contains("New feature"))

        app.menuBars.menuItems["New Scenario"].click()
        XCTAssertTrue(breadcrumbs.label.contains("New scenario"))

        // Deleting the scenario falls back to its still-valid parent feature.
        app.menuBars.menuItems["Delete"].click()
        XCTAssertTrue(breadcrumbs.label.contains("New feature"))
        XCTAssertFalse(breadcrumbs.label.contains("New scenario"))

        // Deleting the feature keeps a valid selection on a sibling feature.
        app.menuBars.menuItems["Delete"].click()
        XCTAssertEqual(breadcrumbs.label, "Login")
        XCTAssertEqual(app.descendants(matching: .any)["selected-detail"].label, "Login")
    }

    func testStandardMenuCommandsExist() {
        let app = launch(with: "--ui-testing-sample", workspace: Self.sampleWorkspace)
        XCTAssertTrue(app.descendants(matching: .any)["main-sidebar"].waitForExistence(timeout: 3))

        for command in ["New Feature", "New Scenario", "Export…", "Delete", "Settings…", "Undo", "Redo"] {
            XCTAssertTrue(app.menuBars.menuItems[command].exists, "Missing menu command: \(command)")
        }
    }

    func testPrimaryKeyboardShortcutsInvokeCommands() {
        let app = launch(with: "--ui-testing-sample", workspace: Self.sampleWorkspace)
        let breadcrumbs = app.descendants(matching: .any)["toolbar-breadcrumbs"]
        let export = app.descendants(matching: .any)["toolbar-export"]
        XCTAssertTrue(breadcrumbs.waitForExistence(timeout: 3))

        app.typeKey("n", modifierFlags: .command)
        XCTAssertTrue(breadcrumbs.label.contains("New feature"))
        app.typeKey("n", modifierFlags: [.command, .shift])
        XCTAssertTrue(breadcrumbs.label.contains("New scenario"))

        XCTAssertEqual(export.value as? String, "0")
        app.typeKey("e", modifierFlags: .command)
        XCTAssertEqual(export.value as? String, "1")

        app.typeKey(",", modifierFlags: .command)
        XCTAssertTrue(app.descendants(matching: .any)["settings-placeholder"].waitForExistence(timeout: 2))
    }

    func testWindowFrameRestoresAcrossRelaunch() {
        let app = launch(with: "--ui-testing-empty")
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 3))
        let originalFrame = window.frame
        let titleBar = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.02))
        titleBar.press(
            forDuration: 0.1,
            thenDragTo: titleBar.withOffset(CGVector(dx: 80, dy: 40))
        )
        let movedFrame = window.frame
        XCTAssertGreaterThan(abs(movedFrame.minX - originalFrame.minX), 2)
        XCTAssertGreaterThan(abs(movedFrame.minY - originalFrame.minY), 2)

        app.terminate()
        app.launch()
        let restored = app.windows.firstMatch
        XCTAssertTrue(restored.waitForExistence(timeout: 3))
        XCTAssertEqual(restored.frame.width, movedFrame.width, accuracy: 2)
        XCTAssertEqual(restored.frame.height, movedFrame.height, accuracy: 2)
        XCTAssertEqual(restored.frame.minX, movedFrame.minX, accuracy: 2)
        XCTAssertEqual(restored.frame.minY, movedFrame.minY, accuracy: 2)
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
