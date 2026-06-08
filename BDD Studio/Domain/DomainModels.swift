import Foundation

struct Workspace: Codable, Equatable, Identifiable, Sendable {
    static let currentSchemaVersion = 1

    var id: UUID
    var schemaVersion: Int
    var features: [Feature]
    var preferences: Preferences

    enum CodingKeys: String, CodingKey { case id, schemaVersion, features, preferences }

    init(
        id: UUID,
        schemaVersion: Int = Workspace.currentSchemaVersion,
        features: [Feature],
        preferences: Preferences
    ) {
        self.id = id
        self.schemaVersion = schemaVersion
        self.features = features
        self.preferences = preferences
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? Self.currentSchemaVersion
        features = try container.decode([Feature].self, forKey: .features)
        preferences = try container.decode(Preferences.self, forKey: .preferences)
    }

    static func empty(idGenerator: () -> UUID = UUID.init) -> Workspace {
        Workspace(id: idGenerator(), features: [], preferences: Preferences(id: Preferences.defaultID))
    }

    func sanitizedForPresentation() -> Workspace {
        var workspace = self
        workspace.preferences = preferences.sanitized(for: self)
        return workspace
    }
}

struct Feature: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var name: String
    var description: String
    var tags: [String]
    var background: [Step]
    var scenarios: [Scenario]

    enum CodingKeys: String, CodingKey { case id, name, description, tags, background, scenarios }

    init(
        id: UUID,
        name: String,
        description: String = "",
        tags: [String] = [],
        background: [Step] = [],
        scenarios: [Scenario] = []
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.tags = tags
        self.background = background
        self.scenarios = scenarios
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        tags = try container.decodeIfPresent([String].self, forKey: .tags) ?? []
        background = try container.decodeIfPresent([Step].self, forKey: .background) ?? []
        scenarios = try container.decodeIfPresent([Scenario].self, forKey: .scenarios) ?? []
    }

    static func newFeature(idGenerator: () -> UUID = UUID.init) -> Feature {
        Feature(id: idGenerator(), name: "New feature")
    }
}

struct Scenario: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var name: String
    var tags: [String]
    var kind: ScenarioKind
    var steps: [Step]
    var examples: Table

    enum CodingKeys: String, CodingKey { case id, name, tags, kind, steps, examples }

    init(
        id: UUID,
        name: String,
        tags: [String] = [],
        kind: ScenarioKind = .scenario,
        steps: [Step] = [],
        examples: Table = .emptyExamples()
    ) {
        self.id = id
        self.name = name
        self.tags = tags
        self.kind = kind
        self.steps = steps
        self.examples = examples
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        tags = try container.decodeIfPresent([String].self, forKey: .tags) ?? []
        kind = try container.decode(ScenarioKind.self, forKey: .kind)
        steps = try container.decodeIfPresent([Step].self, forKey: .steps) ?? []
        examples = try container.decodeIfPresent(Table.self, forKey: .examples) ?? .emptyExamples()
    }

    static func newScenario(idGenerator: () -> UUID = UUID.init) -> Scenario {
        Scenario(
            id: idGenerator(),
            name: "New scenario",
            steps: [.Given, .When, .Then].map { Step(id: idGenerator(), keyword: $0, text: "") },
            examples: .emptyExamples(idGenerator: idGenerator)
        )
    }
}

enum ScenarioKind: String, Codable, Equatable, Sendable {
    case scenario
    case scenarioOutline
}

struct Step: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var keyword: StepKeyword
    var text: String
    var table: Table?
}

enum StepKeyword: String, Codable, Equatable, Sendable, CaseIterable {
    case Given
    case When
    case Then
    case And
    case But
}

/// Tables preserve their header and row payload exactly as entered.
struct Table: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var headers: [String]
    var rows: [[String]]

    enum CodingKeys: String, CodingKey { case id, headers, rows }

    /// Preserves the exact table shape without trimming or reshaping rows.
    init(id: UUID, headers: [String] = [], rows: [[String]] = []) {
        self.id = id
        self.headers = headers
        self.rows = rows
    }

    /// Legacy compatibility for row-only payloads.
    init(id: UUID, rows: [[String]]) {
        self.init(id: id, headers: rows.first ?? [], rows: Array(rows.dropFirst()))
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)

        if let headers = try container.decodeIfPresent([String].self, forKey: .headers) {
            self.headers = headers
            self.rows = try container.decodeIfPresent([[String]].self, forKey: .rows) ?? []
        } else {
            let legacyRows = try container.decodeIfPresent([[String]].self, forKey: .rows) ?? []
            self.headers = legacyRows.first ?? []
            self.rows = Array(legacyRows.dropFirst())
        }
    }

    static func emptyExamples(idGenerator: () -> UUID = UUID.init) -> Table {
        Table(id: idGenerator(), headers: ["param", "value"], rows: [["", ""]])
    }
}

struct Preferences: Codable, Equatable, Identifiable, Sendable {
    static let defaultID = "preferences"

    var id: String
    var navigation: WorkspaceNavigationState

    enum CodingKeys: String, CodingKey { case id, navigation }

    init(id: String, navigation: WorkspaceNavigationState = .init()) {
        self.id = id
        self.navigation = navigation
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        navigation = try container.decodeIfPresent(WorkspaceNavigationState.self, forKey: .navigation) ?? .init()
    }

    func sanitized(for workspace: Workspace) -> Preferences {
        Preferences(id: id, navigation: navigation.sanitized(for: workspace))
    }
}

struct WorkspaceNavigationState: Codable, Equatable, Sendable {
    var selection: WorkspaceSelection?
    var expandedFeatureIDs: [UUID]
    var expandedScenarioIDs: [UUID]

    init(
        selection: WorkspaceSelection? = nil,
        expandedFeatureIDs: [UUID] = [],
        expandedScenarioIDs: [UUID] = []
    ) {
        self.selection = selection
        self.expandedFeatureIDs = expandedFeatureIDs
        self.expandedScenarioIDs = expandedScenarioIDs
    }

    func sanitized(for workspace: Workspace) -> WorkspaceNavigationState {
        let scenariosByFeature = workspace.features.reduce(into: [UUID: Set<UUID>]()) { result, feature in
            result[feature.id, default: []].formUnion(feature.scenarios.map(\.id))
        }
        let scenarioIDs = Set(scenariosByFeature.values.flatMap { $0 })
        let selectedFeature = selection.flatMap { scenariosByFeature[$0.featureID] == nil ? nil : $0 }
        let selectedScenario = selectedFeature.map { selection in
            WorkspaceSelection(
                featureID: selection.featureID,
                scenarioID: selection.scenarioID.flatMap { scenariosByFeature[selection.featureID]?.contains($0) == true ? $0 : nil }
            )
        }
        return WorkspaceNavigationState(
            selection: selectedScenario,
            expandedFeatureIDs: expandedFeatureIDs.filter { scenariosByFeature[$0] != nil },
            expandedScenarioIDs: expandedScenarioIDs.filter { scenarioIDs.contains($0) }
        )
    }
}

struct WorkspaceSelection: Codable, Equatable, Sendable {
    var featureID: UUID
    var scenarioID: UUID?
}
