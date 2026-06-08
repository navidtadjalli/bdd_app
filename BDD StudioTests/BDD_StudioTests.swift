import XCTest
@testable import BDD_Studio

final class BDD_StudioTests: XCTestCase {
    func testContentViewUsesExpectedTitle() {
        XCTAssertEqual(ContentView.title, "BDD Studio")
    }
}
