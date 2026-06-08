import AppKit
import SwiftUI
import XCTest
@testable import BDD_Studio

final class VisualTokensTests: XCTestCase {
    /// Resolves a SwiftUI color to its sRGB components under a specific native
    /// appearance, so light/dark mapping can be asserted without rendering.
    private func components(_ color: Color, appearance name: NSAppearance.Name) -> [CGFloat] {
        let nsColor = NSColor(color)
        var result: [CGFloat] = [0, 0, 0, 0]
        let appearance = NSAppearance(named: name)!
        appearance.performAsCurrentDrawingAppearance {
            guard let resolved = nsColor.usingColorSpace(.sRGB) else { return }
            result = [
                resolved.redComponent,
                resolved.greenComponent,
                resolved.blueComponent,
                resolved.alphaComponent
            ]
        }
        return result
    }

    func testSidebarBackgroundMapsToAppearanceModes() {
        let light = components(VisualTokens.sidebarBackground, appearance: .aqua)
        let dark = components(VisualTokens.sidebarBackground, appearance: .darkAqua)
        XCTAssertNotEqual(light, dark)
    }

    func testDetailBackgroundMapsToAppearanceModes() {
        let light = components(VisualTokens.detailBackground, appearance: .aqua)
        let dark = components(VisualTokens.detailBackground, appearance: .darkAqua)
        XCTAssertNotEqual(light, dark)
    }

    func testRowHoverMapsToAppearanceModes() {
        let light = components(VisualTokens.rowHover, appearance: .aqua)
        let dark = components(VisualTokens.rowHover, appearance: .darkAqua)
        XCTAssertNotEqual(light, dark)
    }

    func testRowBackgroundSelectionIsOpaqueAccentAndUnselectedIsClear() {
        let selected = components(VisualTokens.rowBackground(selected: true, hovered: false), appearance: .aqua)
        let unselected = components(VisualTokens.rowBackground(selected: false, hovered: false), appearance: .aqua)
        XCTAssertGreaterThan(selected[3], 0)
        XCTAssertEqual(unselected[3], 0, accuracy: 0.0001)
    }
}
