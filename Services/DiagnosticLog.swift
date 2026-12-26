import Foundation
import Observation

struct LogEntry: Codable, Identifiable {
    var id: String { category + "." + name }
    let category, name, value: String
    let date: Date
}

@MainActor @Observable
final class DiagnosticLog {
    private(set) var entries: [LogEntry] = []

    func add(_ category: String, _ name: String, _ value: String) {
        let e = LogEntry(category: category, name: name, value: value, date: .now)
        entries.removeAll { $0.id == e.id }
        entries.append(e)
    }

    func export(json: Bool) throws -> URL {
        let data: Data
        if json {
            let enc = JSONEncoder()
            enc.outputFormatting = [.prettyPrinted, .sortedKeys]
            enc.dateEncodingStrategy = .iso8601
            data = try enc.encode(entries)
        } else {
            let text = entries.map { "[\($0.date.ISO8601Format())] \($0.category) | \($0.name): \($0.value)" }
            data = Data(text.joined(separator: "\n").utf8)
        }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("qa-report.\(json ? "json" : "txt")")
        try data.write(to: url, options: .atomic)
        return url
    }
}
