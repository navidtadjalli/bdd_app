import SwiftUI

@main
struct BDDStudioApp: App {
    var body: some Scene {
        // A single `Window` scene matches the single-workspace design and lets
        // macOS persist and restore the window's size and position natively.
        Window(ContentView.title, id: "main") {
            ContentView()
        }
        .defaultSize(width: 1180, height: 760)
        .windowResizability(.contentMinSize)
        .commands { WorkspaceCommands() }

        Settings {
            SettingsPlaceholderView()
        }
    }
}

/// Placeholder so the native Settings… command (⌘,) exists; task 23 fills it in.
private struct SettingsPlaceholderView: View {
    var body: some View {
        Text("Settings")
            .frame(width: 360, height: 200)
            .accessibilityIdentifier("settings-placeholder")
    }
}
