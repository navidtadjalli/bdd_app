import Foundation

struct GherkinSerializer {
    func serialize(_ feature: Feature) -> String {
        var sections = [featureLines(feature)]

        if !feature.background.isEmpty {
            sections.append(["  Background:"] + stepLines(feature.background, indentation: 4))
        }

        sections.append(contentsOf: feature.scenarios.map(scenarioLines))
        return sections.map { $0.joined(separator: "\n") }.joined(separator: "\n\n") + "\n"
    }

    func featureFilename(for feature: Feature) -> String {
        featureFilenames(for: [feature]).first ?? "feature.feature"
    }

    func featureFilenames(for features: [Feature]) -> [String] {
        var counts: [String: Int] = [:]
        return features.map { feature in
            let slug = filenameSlug(feature.name)
            counts[slug, default: 0] += 1
            let suffix = counts[slug] == 1 ? "" : "_\(counts[slug]!)"
            return "\(slug)\(suffix).feature"
        }
    }

    func validate(_ feature: Feature) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []

        if feature.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(issue("feature.name.empty", .error, "Feature name is required.", featureID: feature.id))
        }

        if feature.scenarios.isEmpty {
            issues.append(issue("feature.scenarios.empty", .info, "Feature has no scenarios.", featureID: feature.id))
        }

        issues += feature.background.flatMap { validateStep(featureID: feature.id, step: $0) }
        issues += feature.scenarios.flatMap { validateScenario(featureID: feature.id, scenario: $0) }
        return issues
    }

    func validate(_ features: [Feature]) -> [ValidationIssue] {
        features.flatMap { validate($0) }
    }

    private func featureLines(_ feature: Feature) -> [String] {
        var lines: [String] = []
        appendTags(feature.tags, indentation: 0, to: &lines)
        lines.append("Feature: \(feature.name)")

        let description = feature.description.trimmingCharacters(in: .whitespacesAndNewlines)
        if !description.isEmpty {
            lines += description.split(
                omittingEmptySubsequences: false,
                whereSeparator: { $0.isNewline }
            ).map {
                let line = String($0).trimmingCharacters(in: .whitespaces)
                return line.isEmpty ? "" : "  \(line)"
            }
        }
        return lines
    }

    private func scenarioLines(_ scenario: Scenario) -> [String] {
        var lines: [String] = []
        appendTags(scenario.tags, indentation: 2, to: &lines)
        let keyword = scenario.kind == .scenarioOutline ? "Scenario Outline" : "Scenario"
        lines.append("  \(keyword): \(scenario.name)")
        lines += stepLines(scenario.steps, indentation: 4)

        if scenario.kind == .scenarioOutline {
            lines += ["", "    Examples:"]
            lines += tableLines(scenario.examples, indentation: 6)
        }
        return lines
    }

    private func validateScenario(featureID: UUID, scenario: Scenario) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []

        if scenario.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(issue("scenario.name.empty", .error, "Scenario name is required.", featureID: featureID, scenarioID: scenario.id))
        }

        issues += scenario.steps.flatMap { validateStep(featureID: featureID, scenarioID: scenario.id, step: $0) }
        if scenario.kind == .scenarioOutline {
            issues += validateExamples(featureID: featureID, scenario: scenario)
        }
        return issues
    }

    private func validateStep(featureID: UUID, scenarioID: UUID? = nil, step: Step) -> [ValidationIssue] {
        guard step.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return [] }
        return [issue("step.text.empty", .warning, "Step text is empty.", featureID: featureID, scenarioID: scenarioID, stepID: step.id)]
    }

    private func validateExamples(featureID: UUID, scenario: Scenario) -> [ValidationIssue] {
        var issues: [ValidationIssue] = []
        let headers = scenario.examples.headers.map(trimmedText)
        let usableHeaders = headers.filter { !$0.isEmpty }
        let headerSet = Set(usableHeaders)
        let hasUsableHeader = !usableHeaders.isEmpty
        let hasUsableRow = scenario.examples.rows.contains { row in
            row.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        }

        if !hasUsableHeader || !hasUsableRow {
            issues.append(issue("scenario.examples.empty", .error, "Scenario outline needs example headers and rows.", featureID: featureID, scenarioID: scenario.id))
        }

        var seenHeaders = Set<String>()
        for (index, header) in headers.enumerated() {
            if header.isEmpty {
                issues.append(issue("scenario.examples.header.empty", .error, "Example header is required.", featureID: featureID, scenarioID: scenario.id, headerIndex: index))
            } else if !seenHeaders.insert(header).inserted {
                issues.append(issue("scenario.examples.header.duplicate", .error, "Example headers must be unique.", featureID: featureID, scenarioID: scenario.id, headerIndex: index))
            }
        }

        guard hasUsableHeader, hasUsableRow else { return issues }

        let placeholders = outlinePlaceholders(in: scenario.steps)
        for placeholder in placeholders where !headerSet.contains(placeholder) {
            issues.append(issue("scenario.examples.placeholder.missing", .error, "Example placeholder '\(placeholder)' is missing from headers.", featureID: featureID, scenarioID: scenario.id))
        }

        var warnedUnused = Set<String>()
        for (index, header) in headers.enumerated() where !header.isEmpty && !placeholders.contains(header) && warnedUnused.insert(header).inserted {
            issues.append(issue("scenario.examples.header.unused", .warning, "Example header '\(header)' is not used.", featureID: featureID, scenarioID: scenario.id, headerIndex: index))
        }

        return issues
    }

    private func outlinePlaceholders(in steps: [Step]) -> [String] {
        var seen = Set<String>()
        var placeholders: [String] = []
        for step in steps {
            for placeholder in placeholders(in: step.text) where seen.insert(placeholder).inserted {
                placeholders.append(placeholder)
            }
        }
        return placeholders
    }

    private func placeholders(in text: String) -> [String] {
        var values: [String] = []
        var current = ""
        var isReading = false
        for character in text {
            if character == "<" {
                current.removeAll(keepingCapacity: true)
                isReading = true
            } else if character == ">" {
                let placeholder = current.trimmingCharacters(in: .whitespacesAndNewlines)
                if isReading && !placeholder.isEmpty {
                    values.append(placeholder)
                }
                isReading = false
            } else if isReading {
                current.append(character)
            }
        }
        return values
    }

    private func filenameSlug(_ name: String) -> String {
        let folded = name.folding(options: [.diacriticInsensitive, .widthInsensitive], locale: Locale(identifier: "en_US_POSIX")).lowercased()
        var slug = ""
        var needsSeparator = false
        for scalar in folded.unicodeScalars {
            if scalar.isASCII && CharacterSet.alphanumerics.contains(scalar) {
                if needsSeparator && !slug.isEmpty {
                    slug.append("-")
                }
                slug.unicodeScalars.append(scalar)
                needsSeparator = false
            } else if !slug.isEmpty {
                needsSeparator = true
            }
        }
        let cleaned = slug.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        return cleaned.isEmpty ? "feature" : cleaned
    }

    private func trimmedText(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func issue(
        _ identifier: String,
        _ severity: ValidationIssue.Severity,
        _ message: String,
        featureID: UUID,
        scenarioID: UUID? = nil,
        stepID: UUID? = nil,
        headerIndex: Int? = nil
    ) -> ValidationIssue {
        ValidationIssue(
            identifier: identifier,
            severity: severity,
            message: message,
            location: ValidationLocation(featureID: featureID, scenarioID: scenarioID, stepID: stepID, headerIndex: headerIndex)
        )
    }

    private func stepLines(_ steps: [Step], indentation: Int) -> [String] {
        steps.flatMap { step in
            var lines = ["\(spaces(indentation))\(step.keyword.rawValue) \(step.text)"]
            if let table = step.table {
                lines += tableLines(table, indentation: indentation + 2)
            }
            return lines
        }
    }

    private func tableLines(_ table: Table, indentation: Int) -> [String] {
        let storedRows = [table.headers] + table.rows
        let columnCount = max(1, storedRows.map(\.count).max() ?? 0)
        let rows = storedRows.map { row in
            (0..<columnCount).map { $0 < row.count ? row[$0] : "" }
        }
        let widths = (0..<columnCount).map { column in
            rows.map { $0[column].count }.max() ?? 0
        }

        return rows.map { row in
            let cells = row.enumerated().map { column, value in
                value + spaces(widths[column] - value.count)
            }
            return "\(spaces(indentation))| \(cells.joined(separator: " | ")) |"
        }
    }

    private func appendTags(_ tags: [String], indentation: Int, to lines: inout [String]) {
        guard !tags.isEmpty else { return }
        lines.append("\(spaces(indentation))\(tags.map { "@\($0)" }.joined(separator: " "))")
    }

    private func spaces(_ count: Int) -> String {
        String(repeating: " ", count: count)
    }
}
