import SwiftUI
#if canImport(AppKit)
import AppKit
#endif

extension Color {
    /// Resolves to a distinct value per native appearance, mapping the design's
    /// light and dark variants onto the platform's own appearance switching.
    init(light: Color, dark: Color) {
        #if canImport(AppKit)
        self = Color(nsColor: NSColor(name: nil) { appearance in
            let match = appearance.bestMatch(from: [.aqua, .darkAqua])
            return NSColor(match == .darkAqua ? dark : light)
        })
        #else
        self = light
        #endif
    }
}

/// Named visual tokens from the design, mapped to the native light and dark
/// appearance modes.
enum VisualTokens {
    static let sidebarBackground = Color(light: Color(white: 0.96), dark: Color(white: 0.13))
    static let detailBackground = Color(light: .white, dark: Color(white: 0.10))
    static let selectionFill = Color.accentColor.opacity(0.16)
    static let rowHover = Color(light: .black.opacity(0.06), dark: .white.opacity(0.09))

    static func rowBackground(selected: Bool, hovered: Bool) -> Color {
        if selected { return selectionFill }
        return hovered ? rowHover : .clear
    }
}
