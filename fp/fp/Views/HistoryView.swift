import SwiftUI

// MARK: - HistoryView

struct HistoryView: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                MagicTheme.background
                    .ignoresSafeArea()

                Group {
                    if taskViewModel.archivedTasks.isEmpty {
                        ContentUnavailableView(
                            "尚無典藏卷宗",
                            systemImage: "archivebox",
                            description: Text("完成委託後會自動封存在這裡。")
                        )
                        .foregroundStyle(MagicTheme.lightText)
                        .padding()
                    } else {
                        ScrollView {
                            VStack(spacing: 6) {
                                statsBar
                                    .padding(.bottom, 4)

                                LazyVStack(spacing: 14) {
                                    ForEach(taskViewModel.archivedTasks) { task in
                                        ArchivedTaskRow(task: task)
                                    }
                                }
                            }
                            .padding(16)
                        }
                    }
                }
            }
            .navigationTitle("典藏")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }

    // MARK: - Stats Bar

    private var statsBar: some View {
        HStack(spacing: 16) {
            statBadge(
                label: "已完成",
                value: "\(taskViewModel.archivedTasks.count)",
                icon: "checkmark.seal.fill"
            )

            if let topLocation = mostFrequentLocation {
                statBadge(
                    label: "最常地點",
                    value: topLocation,
                    icon: "mappin.circle.fill"
                )
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func statBadge(label: String, value: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(MagicTheme.gold)

            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(MagicTheme.mutedInk)
                Text(value)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(MagicTheme.ink)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(MagicTheme.parchment.opacity(0.9), in: Capsule())
        .overlay(Capsule().stroke(MagicTheme.gold.opacity(0.3), lineWidth: 0.8))
    }

    private var mostFrequentLocation: String? {
        let counts = Dictionary(
            grouping: taskViewModel.archivedTasks,
            by: { $0.location.id }
        )
        guard let topEntry = counts.max(by: { $0.value.count < $1.value.count }) else {
            return nil
        }
        return topEntry.value.first?.location.name
    }
}

// MARK: - Archived Task Row

private struct ArchivedTaskRow: View {
    let task: CampusTask
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title2)
                        .foregroundStyle(MagicTheme.emerald)
                        .frame(width: 34, height: 34)
                        .background(MagicTheme.goldLight.opacity(0.22), in: Circle())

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

                        if let completedAt = task.completedAt {
                            Label(
                                completedAt.formatted(date: .abbreviated, time: .shortened),
                                systemImage: "clock"
                            )
                            .font(.caption)
                            .foregroundStyle(MagicTheme.mutedInk)
                        }
                    }

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(MagicTheme.gold)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(task.actions) { action in
                        HStack(spacing: 8) {
                            Image(systemName: "seal.fill")
                                .font(.caption)
                                .foregroundStyle(MagicTheme.emerald)

                            Text(action.content)
                                .font(.subheadline)
                                .foregroundStyle(MagicTheme.mutedInk)
                        }
                    }
                }
                .padding(.top, 4)
                .padding(.leading, 46)
                .transition(
                    .asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .top)),
                        removal: .opacity
                    )
                )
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

#Preview {
    HistoryView()
        .environmentObject(TaskViewModel())
}
