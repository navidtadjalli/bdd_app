import Foundation

struct Workspace: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var features: [Feature]
    var preferences: Preferences
}

struct Feature: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var name: String
    var scenarios: [Scenario]
}

struct Scenario: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var name: String
    var kind: ScenarioKind
    var steps: [Step]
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

struct Table: Codable, Equatable, Identifiable, Sendable {
    var id: UUID
    var rows: [[String]]
}

struct Preferences: Codable, Equatable, Identifiable, Sendable {
    var id: String
}
