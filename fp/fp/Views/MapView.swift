import SwiftUI

// MARK: - MapView

struct MapView: View {
    @EnvironmentObject private var taskViewModel: TaskViewModel
    @StateObject private var mapViewModel = MapViewModel()
    @State private var selectedGroup: MapLocationGroup?

    // Zoom & Pan state
    @State private var mapScale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var mapOffset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    private let minScale: CGFloat = 1.0
    private let maxScale: CGFloat = 4.0

    private var locationGroups: [MapLocationGroup] {
        mapViewModel.activeLocationGroups(from: taskViewModel.tasks)
    }

    private func groupUrgencyColor(_ group: MapLocationGroup) -> Color {
        let minDays = group.tasks.compactMap(\.daysUntilDue).min()
        return MagicTheme.urgencyColor(daysRemaining: minDays)
    }

    private var campusImage: Image {
        if let path = Bundle.main.path(forResource: "image1", ofType: "webp"),
           let uiImage = UIImage(contentsOfFile: path) {
            return Image(uiImage: uiImage)
        }
        return Image(systemName: "map")
    }

    var body: some View {
        NavigationStack {
            ZStack {
                MagicTheme.background
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        mapHeader
                        campusMap
                        locationSummary
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 18)
                }
            }
            .navigationTitle("地圖")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }

    // MARK: - Header

    private var mapHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("中原魔法校園")
                .font(.system(.title2, design: .serif).weight(.bold))
                .foregroundStyle(MagicTheme.lightText)

            Text("有委託的地點會在地圖上浮現魔法標記。")
                .font(.subheadline)
                .foregroundStyle(MagicTheme.lightTextMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Campus Map (zoomable + pannable)

    private var campusMap: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(MagicTheme.parchment)
                    .shadow(color: MagicTheme.cardShadow, radius: 14, x: 0, y: 6)

                // Zoomable container: image + markers move together
                ZStack {
                    campusImage
                        .resizable()
                        .scaledToFit()
                        .saturation(0.92)
                        .contrast(1.03)
                        .overlay(
                            MagicTheme.goldLight.opacity(0.08)
                                .blendMode(.overlay)
                        )

                    // Markers on image coordinate space
                    ForEach(locationGroups) { group in
                        FloatingMarker(
                            group: group,
                            isSelected: selectedGroup?.id == group.id,
                            urgencyColor: groupUrgencyColor(group)
                        ) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                selectedGroup = selectedGroup?.id == group.id ? nil : group
                            }
                        }
                        .position(
                            x: size.width * group.location.mapX,
                            y: size.height * group.location.mapY
                        )
                    }
                }
                .scaleEffect(mapScale)
                .offset(mapOffset)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(6)

                // Gold border (fixed, not zoomed)
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        LinearGradient(
                            colors: [MagicTheme.gold.opacity(0.7), MagicTheme.goldLight.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2.2
                    )
                    .padding(6)

                // Callout (fixed overlay, not zoomed)
                if let selectedGroup {
                    callout(for: selectedGroup)
                        .frame(width: min(size.width - 32, 330))
                        .position(x: size.width / 2, y: size.height - 92)
                        .transition(.scale(scale: 0.88).combined(with: .opacity))
                        .zIndex(10)
                }
            }
            .overlay(alignment: .topTrailing) {
                HStack(spacing: 8) {
                    if mapScale > 1.05 {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                mapScale = 1.0
                                lastScale = 1.0
                                mapOffset = .zero
                                lastOffset = .zero
                            }
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(MagicTheme.ink)
                                .frame(width: 30, height: 30)
                                .background(MagicTheme.goldLight.opacity(0.65), in: Circle())
                                .overlay(Circle().stroke(MagicTheme.gold.opacity(0.5), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .transition(.scale.combined(with: .opacity))
                    }

                    compassBadge
                }
                .padding(16)
            }
            .contentShape(Rectangle())
            .gesture(mapGestures(containerSize: size))
            .onTapGesture(count: 2) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                    if mapScale > 1.5 {
                        mapScale = 1.0
                        lastScale = 1.0
                        mapOffset = .zero
                        lastOffset = .zero
                    } else {
                        mapScale = 2.5
                        lastScale = 2.5
                    }
                }
            }
        }
        .aspectRatio(1450.0 / 1085.0, contentMode: .fit)
    }

    // MARK: - Gestures

    private func mapGestures(containerSize: CGSize) -> some Gesture {
        let drag = DragGesture()
            .onChanged { value in
                guard mapScale > 1.0 else { return }
                mapOffset = CGSize(
                    width: lastOffset.width + value.translation.width,
                    height: lastOffset.height + value.translation.height
                )
            }
            .onEnded { _ in
                lastOffset = clampOffset(mapOffset, scale: mapScale, size: containerSize)
                withAnimation(.easeOut(duration: 0.2)) {
                    mapOffset = lastOffset
                }
            }

        let magnify = MagnifyGesture()
            .onChanged { value in
                let proposed = lastScale * value.magnification
                mapScale = min(max(proposed, minScale), maxScale)
            }
            .onEnded { _ in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    if mapScale < minScale { mapScale = minScale }
                    if mapScale > maxScale { mapScale = maxScale }
                    lastScale = mapScale
                    let clamped = clampOffset(mapOffset, scale: mapScale, size: containerSize)
                    mapOffset = clamped
                    lastOffset = clamped
                }
            }

        return magnify.simultaneously(with: drag)
    }

    private func clampOffset(_ offset: CGSize, scale: CGFloat, size: CGSize) -> CGSize {
        let maxX = max((size.width * (scale - 1)) / 2, 0)
        let maxY = max((size.height * (scale - 1)) / 2, 0)
        return CGSize(
            width: min(max(offset.width, -maxX), maxX),
            height: min(max(offset.height, -maxY), maxY)
        )
    }

    // MARK: - Compass Badge

    private var compassBadge: some View {
        Label("活躍 \(locationGroups.count)", systemImage: "sparkles")
            .font(.caption.weight(.bold))
            .foregroundStyle(MagicTheme.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(MagicTheme.goldLight.opacity(0.65), in: Capsule())
            .overlay(Capsule().stroke(MagicTheme.gold.opacity(0.5), lineWidth: 1))
            .shadow(color: MagicTheme.cardShadow, radius: 4, x: 0, y: 2)
    }

    // MARK: - Callout

    private func callout(for group: MapLocationGroup) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(group.location.name)
                        .font(.system(.headline, design: .serif).weight(.bold))
                        .foregroundStyle(MagicTheme.ink)
                    Text(group.location.name)
                        .font(.caption)
                        .foregroundStyle(MagicTheme.mutedInk)
                }

                Spacer()

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedGroup = nil
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(MagicTheme.ruby.opacity(0.75))
                }
                .buttonStyle(.plain)
            }

            ForEach(group.tasks) { task in
                let taskUrgency = MagicTheme.urgencyColor(daysRemaining: task.daysUntilDue)
                HStack(alignment: .top, spacing: 8) {
                    Circle()
                        .fill(taskUrgency)
                        .frame(width: 8, height: 8)
                        .padding(.top, 6)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(MagicTheme.ink)
                        if let note = task.locationNote {
                            Text(note)
                                .font(.caption)
                                .foregroundStyle(MagicTheme.goldLight)
                        }
                        HStack(spacing: 8) {
                            Text("完成度 \(task.progressText)")
                                .font(.caption)
                                .foregroundStyle(MagicTheme.mutedInk)
                            if let dueDate = task.dueDate {
                                Text(dueDate.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(taskUrgency)
                            }
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(MagicTheme.parchment.opacity(0.97), in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(MagicTheme.gold.opacity(0.6), lineWidth: 1.4)
        )
        .shadow(color: MagicTheme.cardShadow, radius: 12, x: 0, y: 6)
    }

    // MARK: - Location Summary

    private var locationSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("地圖上的魔法回響")
                .font(.system(.headline, design: .serif).weight(.bold))
                .foregroundStyle(MagicTheme.ink)

            if locationGroups.isEmpty {
                ContentUnavailableView(
                    "目前沒有浮現的委託",
                    systemImage: "sparkles",
                    description: Text("建立委託後，對應地點會在地圖上發光。")
                )
                .foregroundStyle(MagicTheme.mutedInk)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                VStack(spacing: 10) {
                    ForEach(locationGroups) { group in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                selectedGroup = group
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(MagicTheme.gold)
                                    .frame(width: 28, height: 28)
                                    .background(MagicTheme.goldLight.opacity(0.25), in: Circle())

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(group.location.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(MagicTheme.ink)
                                    Text(group.location.name)
                                        .font(.caption)
                                        .foregroundStyle(MagicTheme.mutedInk)
                                }

                                Spacer()

                                Text("\(group.tasks.count) 份")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(MagicTheme.ruby)
                            }
                            .padding(12)
                            .background(MagicTheme.parchment.opacity(0.9), in: RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(MagicTheme.gold.opacity(0.3), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(14)
        .background(MagicTheme.parchment, in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(MagicTheme.gold.opacity(0.45), lineWidth: 1.2)
        )
        .shadow(color: MagicTheme.cardShadow, radius: 8, x: 0, y: 4)
    }
}

// MARK: - Floating Marker

private struct FloatingMarker: View {
    let group: MapLocationGroup
    let isSelected: Bool
    let urgencyColor: Color
    let onTap: () -> Void

    @State private var isAnimating = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [urgencyColor.opacity(0.35), urgencyColor.opacity(0.0)],
                            center: .center,
                            startRadius: 4,
                            endRadius: 28
                        )
                    )
                    .frame(width: 56, height: 56)
                    .scaleEffect(isAnimating ? 1.18 : 0.92)
                    .opacity(isAnimating ? 0.5 : 0.85)

                Circle()
                    .stroke(urgencyColor.opacity(0.8), lineWidth: 2)
                    .frame(width: 34, height: 34)
                    .shadow(color: urgencyColor.opacity(0.4), radius: 4)

                Image(systemName: "sparkle")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(urgencyColor)
                    .shadow(color: urgencyColor.opacity(0.6), radius: 5)

                Text("\(group.tasks.count)")
                    .font(.caption2.weight(.black))
                    .foregroundStyle(.white)
                    .frame(width: 18, height: 18)
                    .background(urgencyColor, in: Circle())
                    .overlay(Circle().stroke(MagicTheme.parchment, lineWidth: 1.2))
                    .offset(x: 17, y: -16)
            }
            .offset(y: isSelected ? -6 : (isAnimating ? -3 : 0))
            .scaleEffect(isSelected ? 1.12 : 1.0)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(group.location.name) 有 \(group.tasks.count) 個未完成委託")
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(
                .easeInOut(duration: 1.6)
                .repeatForever(autoreverses: true)
            ) {
                isAnimating = true
            }
        }
    }
}

#Preview {
    MapView()
        .environmentObject(TaskViewModel())
}
