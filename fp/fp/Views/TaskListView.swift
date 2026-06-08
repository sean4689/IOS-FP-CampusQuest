import SwiftUI

struct TaskListView: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel
    @State private var isPresentingNewTask = false

    var body: some View {
        NavigationStack {
            Group {
                if taskViewModel.activeTasks.isEmpty {
                    ContentUnavailableView("沒有進行中任務", systemImage: "checkmark.circle", description: Text("點選右上角新增校園任務。"))
                        .transition(.opacity)
                } else {
                    List {
                        ForEach(taskViewModel.activeTasks) { task in
                            ActiveTaskRow(task: task)
                                .environmentObject(taskViewModel)
                                .transition(.opacity.combined(with: .move(edge: .trailing)))
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("任務")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            isPresentingNewTask = true
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityLabel("新增任務")
                }
            }
            .sheet(isPresented: $isPresentingNewTask) {
                NewTaskView()
                    .environmentObject(taskViewModel)
            }
        }
    }
}

private struct ActiveTaskRow: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel
    let task: CampusTask

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.name)
                        .font(.headline)
                    Label(task.location.name, systemImage: "mappin.and.ellipse")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(task.progressText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.blue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.blue.opacity(0.12), in: Capsule())
            }

            VStack(spacing: 8) {
                ForEach(task.actions) { action in
                    Button {
                        taskViewModel.toggleAction(taskID: task.id, actionID: action.id)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: action.isCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(action.isCompleted ? .green : .secondary)
                                .frame(width: 28, height: 28)
                            Text(action.content)
                                .strikethrough(action.isCompleted)
                                .foregroundStyle(action.isCompleted ? .secondary : .primary)
                            Spacer()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.vertical, 6)
    }
}

private struct NewTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var taskViewModel: TaskViewModel

    @State private var selectedLocation = CampusLocation.allLocations[0]
    @State private var taskName = ""
    @State private var actionContents = [""]

    private var canSave: Bool {
        !taskName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func addAction() {
        actionContents.append("")
    }

    private func removeAction(at index: Int) {
        guard actionContents.indices.contains(index) else { return }
        actionContents.remove(at: index)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Button("取消") {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            dismiss()
                        }
                    }

                    Spacer()

                    Text("新增任務")
                        .font(.headline)

                    Spacer()

                    Button("儲存") {
                        taskViewModel.addTask(name: taskName, location: selectedLocation, actionContents: actionContents)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
                .padding()

                Form {
                    Section("地點") {
                        Picker("校園地點", selection: $selectedLocation) {
                            ForEach(CampusLocation.allLocations) { location in
                                Text(location.name).tag(location)
                            }
                        }
                    }

                    Section("主任務") {
                        TextField("例如：期末考準備", text: $taskName)
                    }

                    Section("行動細項") {
                        ForEach(actionContents.indices, id: \.self) { index in
                            HStack {
                                TextField("行動內容", text: $actionContents[index])
                                if actionContents.count > 1 {
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            removeAction(at: index)
                                        }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundStyle(.red)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Button {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                                addAction()
                            }
                        } label: {
                            Label("新增行動", systemImage: "plus.circle")
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    TaskListView()
        .environmentObject(TaskViewModel())
}
