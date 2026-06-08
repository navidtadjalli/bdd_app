import Foundation

struct ValidationIssue: Equatable, Sendable {
    enum Severity: String, Equatable, Sendable {
        case error
        case warning
        case info
    }

    var identifier: String
    var severity: Severity
    var message: String
    var location: ValidationLocation?
}

struct ValidationLocation: Equatable, Sendable {
    var featureID: UUID
    var scenarioID: UUID?
    var stepID: UUID?
    var headerIndex: Int?
}
