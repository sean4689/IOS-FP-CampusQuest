import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel

    var body: some View {
        NavigationStack {
            Group {
                if taskViewModel.archivedTasks.isEmpty {
                    ContentUnavailableView("尚無收藏紀錄", systemImage: "archivebox", description: Text("完成任務後會自動移到這裡。"))
                        .transition(.opacity)
                } else {
                    List(taskViewModel.archivedTasks) { task in
                        ArchivedTaskRow(task: task)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("收藏")
        }
    }
}

private struct ArchivedTaskRow: View {
    let task: CampusTask
    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(task.actions) { action in
                    Label(action.content, systemImage: "checkmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.top, 8)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(task.name)
                    .font(.headline)
                HStack(spacing: 8) {
                    Label(task.location.name, systemImage: "mappin.and.ellipse")
                    if let completedAt = task.completedAt {
                        Label(completedAt.formatted(date: .abbreviated, time: .shortened), systemImage: "clock")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isExpanded)
    }
}

#Preview {
    HistoryView()
        .environmentObject(TaskViewModel())
}
