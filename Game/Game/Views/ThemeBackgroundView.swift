import SwiftUI

struct ThemeBackgroundView: View {
    let theme: LevelTheme
    let offset: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: [.black, theme.primaryColor.opacity(0.55), theme.groundColor.opacity(0.9)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                repeatedScenery(in: geometry.size)

                HStack(spacing: 0) {
                    ForEach(0..<3) { index in
                        Rectangle()
                            .fill(index == 1 ? .white.opacity(0.08) : .white.opacity(0.04))
                            .overlay(alignment: .trailing) {
                                if index < 2 {
                                    Rectangle()
                                        .fill(.white.opacity(0.28))
                                        .frame(width: 2)
                                        .padding(.vertical, 36)
                                }
                            }
                    }
                }
            }
        }
    }

    private func repeatedScenery(in size: CGSize) -> some View {
        let itemSpacing: CGFloat = 92
        let itemCount = Int(size.height / itemSpacing) + 5
        let yShift = CGFloat(offset).truncatingRemainder(dividingBy: itemSpacing)

        return ZStack {
            ForEach(0..<itemCount, id: \.self) { index in
                sceneryIcon(index: index)
                    .font(.system(size: 26 + CGFloat(index % 3) * 7, weight: .bold))
                    .foregroundStyle(theme.secondaryColor.opacity(0.5))
                    .position(
                        x: index.isMultiple(of: 2) ? 28 : size.width - 28,
                        y: CGFloat(index) * itemSpacing + yShift - itemSpacing
                    )
            }
        }
    }

    private func sceneryIcon(index: Int) -> some View {
        let name: String
        switch theme {
        case .city:
            name = index.isMultiple(of: 2) ? "building.2.fill" : "light.beacon.max.fill"
        case .forest:
            name = index.isMultiple(of: 2) ? "tree.fill" : "leaf.fill"
        case .subway:
            name = index.isMultiple(of: 2) ? "tram.fill" : "lightspectrum.horizontal"
        }
        return Image(systemName: name)
    }
}

#Preview {
    ThemeBackgroundView(theme: .city, offset: 80)
}
