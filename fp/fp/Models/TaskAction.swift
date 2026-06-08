import Foundation

struct TaskAction: Identifiable, Codable, Hashable {
    let id: UUID
    var content: String
    var isCompleted: Bool

    init(id: UUID = UUID(), content: String, isCompleted: Bool = false) {
        self.id = id
        self.content = content
        self.isCompleted = isCompleted
    }
}
