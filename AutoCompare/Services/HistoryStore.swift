import Foundation

final class HistoryStore {
    static let shared = HistoryStore(fileURL: HistoryStore.defaultFileURL)

    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private let queue = DispatchQueue(label: "com.autocompare.history")

    init(fileURL: URL) {
        self.fileURL = fileURL
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    static var defaultFileURL: URL {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return folder.appendingPathComponent("comparison-history.json")
    }

    func load() -> [ComparisonRecord] {
        queue.sync {
            loadUnlocked()
        }
    }

    func upsert(_ record: ComparisonRecord) throws {
        try queue.sync {
            var records = loadUnlocked().filter { $0.id != record.id }
            records.append(record)
            records.sort { $0.createdAt > $1.createdAt }
            try persistUnlocked(records)
        }
    }

    func delete(id: UUID) throws {
        try queue.sync {
            let records = loadUnlocked().filter { $0.id != id }
            try persistUnlocked(records)
        }
    }

    private func loadUnlocked() -> [ComparisonRecord] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? decoder.decode([ComparisonRecord].self, from: data)) ?? []
    }

    private func persistUnlocked(_ records: [ComparisonRecord]) throws {
        let folder = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let data = try encoder.encode(records)
        try data.write(to: fileURL, options: [.atomic])
    }
}
