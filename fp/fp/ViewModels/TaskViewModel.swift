import Combine
import Foundation
import SwiftUI

@MainActor
final class TaskViewModel: ObservableObject {
    @Published private(set) var tasks: [CampusTask] = []

    var activeTasks: [CampusTask] {
        tasks.filter { !$0.isArchived }
    }

    var archivedTasks: [CampusTask] {
        tasks
            .filter(\.isArchived)
            .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
    }

    init() {
        tasks = DataManager.shared.loadTasks()
    }

    func tasks(at location: CampusLocation) -> [CampusTask] {
        activeTasks.filter { $0.location.id == location.id }
    }

    func addTask(name: String, location: CampusLocation, actionContents: [String], dueDate: Date? = nil, locationNote: String? = nil) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        let cleanedActions = actionContents
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let actions = cleanedActions.isEmpty
            ? [TaskAction(content: trimmedName)]
            : cleanedActions.map { TaskAction(content: $0) }

        let trimmedNote = locationNote?.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalNote = (trimmedNote?.isEmpty ?? true) ? nil : trimmedNote

        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            tasks.insert(CampusTask(name: trimmedName, location: location, actions: actions, dueDate: dueDate, locationNote: finalNote), at: 0)
        }
        persist()
    }

    func toggleAction(taskID: UUID, actionID: UUID) {
        guard let taskIndex = tasks.firstIndex(where: { $0.id == taskID }),
              let actionIndex = tasks[taskIndex].actions.firstIndex(where: { $0.id == actionID }) else {
            return
        }

        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            tasks[taskIndex].actions[actionIndex].isCompleted.toggle()
            archiveTaskIfNeeded(at: taskIndex)
        }
        persist()
    }

    private func archiveTaskIfNeeded(at index: Int) {
        guard !tasks[index].actions.isEmpty,
              tasks[index].actions.allSatisfy(\.isCompleted) else {
            return
        }

        tasks[index].isArchived = true
        tasks[index].completedAt = Date()
    }

    private func persist() {
        DataManager.shared.saveTasks(tasks)
    }
}
