import SwiftUI

struct MapView: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel
    @StateObject private var mapViewModel = MapViewModel()
    @State private var selectedGroup: MapLocationGroup?

    private var locationGroups: [MapLocationGroup] {
        mapViewModel.activeLocationGroups(from: taskViewModel.tasks)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                campusMap
                    .frame(maxWidth: .infinity)
                    .aspectRatio(0.78, contentMode: .fit)
                    .padding(.horizontal)

                locationSummary
            }
            .padding(.vertical)
            .navigationTitle("校園任務地圖")
        }
    }

    private var campusMap: some View {
        GeometryReader { proxy in
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(.green.opacity(0.14))

                mapPaths

                ForEach(CampusLocation.allLocations) { location in
                    buildingLabel(location)
                        .position(x: proxy.size.width * location.mapX, y: proxy.size.height * location.mapY)
                }

                ForEach(locationGroups) { group in
                    marker(for: group)
                        .position(x: proxy.size.width * group.location.mapX, y: proxy.size.height * group.location.mapY - 34)
                }

                if let selectedGroup {
                    callout(for: selectedGroup)
                        .frame(width: min(proxy.size.width - 40, 300))
                        .position(x: proxy.size.width / 2, y: proxy.size.height - 104)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .clipped()
        }
    }

    private var mapPaths: some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 24, y: 80))
                path.addLine(to: CGPoint(x: 340, y: 80))
                path.move(to: CGPoint(x: 52, y: 210))
                path.addLine(to: CGPoint(x: 330, y: 330))
                path.move(to: CGPoint(x: 180, y: 40))
                path.addLine(to: CGPoint(x: 180, y: 420))
            }
            .stroke(.secondary.opacity(0.28), style: StrokeStyle(lineWidth: 10, lineCap: .round))

            RoundedRectangle(cornerRadius: 8)
                .stroke(.secondary.opacity(0.18), lineWidth: 1)
        }
    }

    private func buildingLabel(_ location: CampusLocation) -> some View {
        Text(location.name)
            .font(.caption2.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(.background.opacity(0.9), in: Capsule())
            .overlay(Capsule().stroke(.secondary.opacity(0.2), lineWidth: 1))
    }

    private func marker(for group: MapLocationGroup) -> some View {
        Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                selectedGroup = selectedGroup?.id == group.id ? nil : group
            }
        } label: {
            VStack(spacing: 2) {
                Image(systemName: "mappin.circle.fill")
                    .font(.title)
                    .foregroundStyle(.red)
                    .shadow(radius: 2, y: 1)
                Text("\(group.tasks.count)")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(4)
                    .background(.blue, in: Circle())
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(group.location.name) 有 \(group.tasks.count) 個未完成任務")
    }

    private func callout(for group: MapLocationGroup) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(group.location.name)
                    .font(.headline)
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedGroup = nil
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            ForEach(group.tasks) { task in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 7))
                        .foregroundStyle(.blue)
                        .padding(.top, 6)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.name)
                            .font(.subheadline.weight(.semibold))
                        Text("進度 \(task.progressText)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.secondary.opacity(0.2), lineWidth: 1))
        .shadow(radius: 12, y: 5)
    }

    private var locationSummary: some View {
        Group {
            if locationGroups.isEmpty {
                ContentUnavailableView("目前沒有地圖任務", systemImage: "mappin.slash", description: Text("新增任務後，對應地點會出現在地圖上。"))
                    .transition(.opacity)
            } else {
                List(locationGroups) { group in
                    HStack {
                        Text(group.location.name)
                        Spacer()
                        Text("\(group.tasks.count) 項")
                            .foregroundStyle(.secondary)
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}

#Preview {
    MapView()
        .environmentObject(TaskViewModel())
}
