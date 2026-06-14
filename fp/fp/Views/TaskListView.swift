import SwiftUI

// MARK: - TaskListView

struct TaskListView: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel
    @State private var isPresentingNewTask = false

    var body: some View {
        NavigationStack {
            ZStack {
                MagicTheme.background
                    .ignoresSafeArea()

                Group {
                    if taskViewModel.activeTasks.isEmpty {
                        ContentUnavailableView(
                            "目前沒有待完成的委託",
                            systemImage: "scroll",
                            description: Text("點選右上角建立新的校園委託。")
                        )
                        .foregroundStyle(MagicTheme.lightText)
                        .padding()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 14) {
                                ForEach(taskViewModel.activeTasks) { task in
                                    ActiveTaskRow(task: task)
                                        .environmentObject(taskViewModel)
                                        .transition(
                                            .asymmetric(
                                                insertion: .scale(scale: 0.92).combined(with: .opacity),
                                                removal: .move(edge: .trailing).combined(with: .opacity)
                                            )
                                        )
                                }
                            }
                            .padding(16)
                        }
                    }
                }
            }
            .navigationTitle("委託")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            isPresentingNewTask = true
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(MagicTheme.gold)
                    }
                    .accessibilityLabel("新增委託")
                }
            }
            .sheet(isPresented: $isPresentingNewTask) {
                NewTaskView()
                    .environmentObject(taskViewModel)
            }
        }
    }
}

// MARK: - Active Task Row

private struct ActiveTaskRow: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel
    let task: CampusTask

    private var completedCount: Int {
        task.actions.filter(\.isCompleted).count
    }

    private var progress: Double {
        guard !task.actions.isEmpty else { return 0 }
        return Double(completedCount) / Double(task.actions.count)
    }

    private func dueDateLabel(days: Int) -> String {
        if days < 0 { return "已逾期 \(-days) 天" }
        if days == 0 { return "今天截止" }
        if days == 1 { return "明天截止" }
        return "\(days) 天後截止"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(task.name)
                        .font(.system(.headline, design: .serif).weight(.bold))
                        .foregroundStyle(MagicTheme.ink)

                    Text(task.location.name)
                        .font(.caption)
                        .foregroundStyle(MagicTheme.mutedInk)

                    if let note = task.locationNote {
                        Label(note, systemImage: "mappin.and.ellipse")
                            .font(.caption)
                            .foregroundStyle(MagicTheme.mutedInk)
                    }

                    if let dueDate = task.dueDate {
                        Label(
                            dueDate.formatted(date: .abbreviated, time: .shortened),
                            systemImage: "clock"
                        )
                        .font(.caption)
                        .foregroundStyle(MagicTheme.mutedInk)
                    }

                    if let days = task.daysUntilDue {
                        Label(
                            dueDateLabel(days: days),
                            systemImage: days <= 3 ? "exclamationmark.triangle.fill" : "calendar"
                        )
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(MagicTheme.urgencyColor(daysRemaining: days))
                    }
                }

                Spacer()

                Text(task.progressText)
                    .font(.caption.weight(.black))
                    .foregroundStyle(MagicTheme.ruby)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(MagicTheme.goldLight.opacity(0.3), in: Capsule())
                    .overlay(Capsule().stroke(MagicTheme.gold.opacity(0.3), lineWidth: 0.8))
            }

            ProgressView(value: progress)
                .tint(MagicTheme.emerald)
                .animation(.easeInOut(duration: 0.3), value: progress)

            VStack(spacing: 8) {
                ForEach(task.actions) { action in
                    ActionRow(
                        action: action,
                        onToggle: {
                            taskViewModel.toggleAction(taskID: task.id, actionID: action.id)
                        }
                    )
                }
            }
        }
        .padding(16)
        .background(MagicTheme.parchment, in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(MagicTheme.gold.opacity(0.45), lineWidth: 1.2)
        )
        .shadow(color: MagicTheme.cardShadow, radius: 10, x: 0, y: 5)
    }
}

// MARK: - Action Row (with seal stamp animation)

private struct ActionRow: View {
    let action: TaskAction
    let onToggle: () -> Void

    @State private var sealBounce = false

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                sealBounce = true
            }
            onToggle()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                sealBounce = false
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: action.isCompleted ? "seal.fill" : "seal")
                    .font(.title3)
                    .foregroundStyle(action.isCompleted ? MagicTheme.emerald : MagicTheme.gold)
                    .scaleEffect(sealBounce ? 1.3 : 1.0)
                    .frame(width: 28, height: 28)

                Text(action.content)
                    .strikethrough(action.isCompleted)
                    .foregroundStyle(action.isCompleted ? MagicTheme.mutedInk : MagicTheme.ink)

                Spacer()
            }
            .padding(10)
            .background(
                action.isCompleted
                    ? MagicTheme.emerald.opacity(0.06)
                    : MagicTheme.parchmentDeep.opacity(0.35),
                in: RoundedRectangle(cornerRadius: 8)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - New Task View

private struct NewTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var taskViewModel: TaskViewModel

    @State private var selectedLocation = CampusLocation.allLocations[0]
    @State private var locationNote = ""
    @State private var taskName = ""
    @State private var actionContents = [""]
    @State private var hasDueDate = false
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now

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
            ZStack {
                MagicTheme.background
                    .ignoresSafeArea()

                Form {
                    Section("地點") {
                        Picker("校園地點", selection: $selectedLocation) {
                            ForEach(CampusLocation.allLocations) { location in
                                Text(location.name).tag(location)
                            }
                        }
                        TextField("備註細節（如：3樓 301教室）", text: $locationNote)
                    }

                    Section("委託名稱") {
                        TextField("例如：期末考準備", text: $taskName)
                    }

                    Section("截止時間") {
                        Toggle("設定截止時間", isOn: $hasDueDate.animation(.easeInOut(duration: 0.2)))
                        if hasDueDate {
                            DatePicker(
                                "日期",
                                selection: $dueDate,
                                in: Date.now...,
                                displayedComponents: [.date]
                            )
                            DatePicker(
                                "時間",
                                selection: $dueDate,
                                displayedComponents: [.hourAndMinute]
                            )
                        }
                    }

                    Section("行動線索") {
                        ForEach(actionContents.indices, id: \.self) { index in
                            HStack {
                                TextField("線索內容", text: $actionContents[index])
                                if actionContents.count > 1 {
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            removeAction(at: index)
                                        }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundStyle(MagicTheme.ruby)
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
                            Label("新增線索", systemImage: "plus.circle")
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("建立新委託")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(hex: 0x2B1D16), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(MagicTheme.ruby)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        taskViewModel.addTask(
                            name: taskName,
                            location: selectedLocation,
                            actionContents: actionContents,
                            dueDate: hasDueDate ? dueDate : nil,
                            locationNote: locationNote
                        )
                        dismiss()
                    }
                    .disabled(!canSave)
                    .foregroundStyle(canSave ? MagicTheme.ruby : MagicTheme.mutedInk)
                }
            }
        }
    }
}

#Preview {
    TaskListView()
        .environmentObject(TaskViewModel())
}
