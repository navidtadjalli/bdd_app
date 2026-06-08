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
