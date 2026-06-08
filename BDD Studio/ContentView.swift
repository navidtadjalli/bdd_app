import SwiftUI

struct ContentView: View {
    static let title = "BDD Studio"

    var body: some View {
        Text(Self.title)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
    }
}

#Preview {
    ContentView()
}
