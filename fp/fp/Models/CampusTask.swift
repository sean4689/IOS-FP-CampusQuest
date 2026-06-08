import Foundation

struct CampusTask: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var location: CampusLocation
    var actions: [TaskAction]
    var isArchived: Bool
    var completedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        location: CampusLocation,
        actions: [TaskAction],
        isArchived: Bool = false,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.location = location
        self.actions = actions
        self.isArchived = isArchived
        self.completedAt = completedAt
    }

    var progressText: String {
        "\(actions.filter(\.isCompleted).count)/\(actions.count)"
    }
}
