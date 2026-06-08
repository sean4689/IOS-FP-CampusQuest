import Foundation

final class DataManager {
    static let shared = DataManager()

    private let fileName = "tasks.json"
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    private init() {
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    }

    func loadTasks() -> [CampusTask] {
        let url = tasksFileURL

        guard FileManager.default.fileExists(atPath: url.path) else {
            return []
        }

        do {
            let data = try Data(contentsOf: url)
            return try decoder.decode([CampusTask].self, from: data)
        } catch {
            print("Failed to load tasks.json: \(error)")
            return []
        }
    }

    func saveTasks(_ tasks: [CampusTask]) {
        do {
            let data = try encoder.encode(tasks)
            try data.write(to: tasksFileURL, options: [.atomic])
        } catch {
            print("Failed to save tasks.json: \(error)")
        }
    }

    private var tasksFileURL: URL {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documentsDirectory.appendingPathComponent(fileName)
    }
}
