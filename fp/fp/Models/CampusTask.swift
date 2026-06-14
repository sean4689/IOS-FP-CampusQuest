import Foundation

struct CampusTask: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var location: CampusLocation
    var actions: [TaskAction]
    var isArchived: Bool
    var completedAt: Date?
    var dueDate: Date?
    var locationNote: String?

    init(
        id: UUID = UUID(),
        name: String,
        location: CampusLocation,
        actions: [TaskAction],
        isArchived: Bool = false,
        completedAt: Date? = nil,
        dueDate: Date? = nil,
        locationNote: String? = nil
    ) {
        self.id = id
        self.name = name
        self.location = location
        self.actions = actions
        self.isArchived = isArchived
        self.completedAt = completedAt
        self.dueDate = dueDate
        self.locationNote = locationNote
    }

    var progressText: String {
        "\(actions.filter(\.isCompleted).count)/\(actions.count)"
    }

    var daysUntilDue: Int? {
        guard let dueDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: dueDate)).day
    }
}
