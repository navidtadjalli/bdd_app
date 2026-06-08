import XCTest

final class BDD_StudioUITests: XCTestCase {
    func testLaunchSmoke() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["BDD Studio"].waitForExistence(timeout: 2))
    }
}
