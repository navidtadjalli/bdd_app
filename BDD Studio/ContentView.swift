import SwiftUI

struct ContentView: View {
    static let title = "BDD Studio"
    private static let sidebarWidth: CGFloat = 264
    private static let minimumSize = CGSize(width: 800, height: 520)

    private let workspace: Workspace
    @State private var selection: WorkspaceSelection?
    @State private var expandedFeatureIDs: Set<UUID>
    @State private var hoveredID: UUID?

    init(workspace: Workspace? = nil) {
        let workspace = workspace ?? Self.launchWorkspace()
        self.workspace = workspace
        _selection = State(initialValue: workspace.preferences.navigation.selection)
        _expandedFeatureIDs = State(initialValue: Set(workspace.features.map(\.id)))
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: Self.sidebarWidth)
                .background(.bar)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("main-sidebar")

            Divider()
            detail
        }
        .frame(minWidth: Self.minimumSize.width, minHeight: Self.minimumSize.height)
        .accessibilityIdentifier("main-window-shell")
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Self.title)
                .font(.headline)
                .padding(.horizontal, 16)
                .padding(.top, 12)
            Text("Features")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

            if workspace.features.isEmpty {
                VStack(spacing: 8) {
                    Text("No features yet")
                        .font(.callout.weight(.medium))
                }
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("empty-sidebar")
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(workspace.features) { feature in
                            featureGroup(feature)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 12)
                }
            }
        }
    }

    private func featureGroup(_ feature: Feature) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Button {
                    toggle(feature.id)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.semibold))
                        .rotationEffect(.degrees(isExpanded(feature.id) ? 90 : 0))
                        .frame(width: 18, height: 18)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isExpanded(feature.id) ? "Collapse \(feature.name)" : "Expand \(feature.name)")
                .accessibilityIdentifier("feature-toggle-\(feature.id)")

                Button {
                    selection = WorkspaceSelection(featureID: feature.id, scenarioID: nil)
                } label: {
                    Text(feature.name.isEmpty ? "Untitled" : feature.name)
                        .fontWeight(.semibold)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("feature-\(feature.id)")

                Text("\(feature.scenarios.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("\(feature.scenarios.count) scenarios")
                    .accessibilityIdentifier("feature-count-\(feature.id)")
            }
            .padding(.horizontal, 8)
            .frame(height: 34)
            .background(rowBackground(for: feature.id, selected: isSelected(feature)))
            .clipShape(RoundedRectangle(cornerRadius: 7))
            .onHover { hoveredID = $0 ? feature.id : nil }

            if isExpanded(feature.id) {
                ForEach(feature.scenarios) { scenario in
                    scenarioRow(scenario, featureID: feature.id)
                }
            }
        }
    }

    private func scenarioRow(_ scenario: Scenario, featureID: UUID) -> some View {
        Button {
            selection = WorkspaceSelection(featureID: featureID, scenarioID: scenario.id)
        } label: {
            Label {
                Text(scenario.name.isEmpty ? "Untitled" : scenario.name)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } icon: {
                Image(systemName: scenario.kind == .scenarioOutline ? "tablecells" : "text.badge.checkmark")
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(.secondary)
        .padding(.leading, 30)
        .padding(.trailing, 8)
        .frame(height: 30)
        .background(rowBackground(for: scenario.id, selected: selection?.scenarioID == scenario.id))
        .clipShape(RoundedRectangle(cornerRadius: 7))
        .onHover { hoveredID = $0 ? scenario.id : nil }
        .accessibilityValue(selection?.scenarioID == scenario.id ? "Selected" : "")
        .accessibilityIdentifier("scenario-\(scenario.id)")
    }

    private var detail: some View {
        Text(detailTitle)
            .font(.title3.weight(.semibold))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
            .accessibilityIdentifier(selection == nil ? "empty-detail" : "selected-detail")
    }

    private var detailTitle: String {
        selectedScenario?.name
            ?? selectedFeature?.name
            ?? (workspace.features.isEmpty ? "No features" : "No feature selected")
    }

    private var selectedFeature: Feature? {
        workspace.features.first { $0.id == selection?.featureID }
    }

    private var selectedScenario: Scenario? {
        selectedFeature?.scenarios.first { $0.id == selection?.scenarioID }
    }

    private func isExpanded(_ id: UUID) -> Bool {
        expandedFeatureIDs.contains(id)
    }

    private func toggle(_ id: UUID) {
        if isExpanded(id) {
            expandedFeatureIDs.remove(id)
        } else {
            expandedFeatureIDs.insert(id)
        }
    }

    private func isSelected(_ feature: Feature) -> Bool {
        selection?.featureID == feature.id && selection?.scenarioID == nil
    }

    private func rowBackground(for id: UUID, selected: Bool) -> Color {
        selected ? Color.accentColor.opacity(0.16) : Color.primary.opacity(hoveredID == id ? 0.06 : 0)
    }

    private static func launchWorkspace() -> Workspace {
        if CommandLine.arguments.contains("--ui-testing-empty") { return .empty() }
        if let fixture = ProcessInfo.processInfo.environment["BDD_STUDIO_UI_WORKSPACE"],
           let data = fixture.data(using: .utf8),
           let workspace = try? JSONDecoder().decode(Workspace.self, from: data) {
            return workspace.sanitizedForPresentation()
        }
        return (try? WorkspaceStore().load().workspace) ?? .empty()
    }
}
