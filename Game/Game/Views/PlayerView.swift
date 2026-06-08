import SwiftUI

struct PlayerView: View {
    let state: PlayerState

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let runBounce = state == .running ? sin(time * 14) * 4 : 0
            let jumpOffset = state == .jumping ? -44.0 : 0.0

            ZStack {
                legPair(time: time)
                    .offset(y: bodyHeight * 0.36)
                    .opacity(state == .sliding ? 0.2 : 1)

                RoundedRectangle(cornerRadius: 12)
                    .fill(bodyColor)
                    .frame(width: 48, height: bodyHeight)
                    .shadow(color: .black.opacity(0.25), radius: 8, y: 4)

                Circle()
                    .fill(.white.opacity(0.9))
                    .frame(width: 14, height: 14)
                    .offset(y: -bodyHeight * 0.22)
            }
            .offset(y: jumpOffset + runBounce)
            .scaleEffect(state == .jumping ? 1.08 : 1.0)
            .rotationEffect(.degrees(state == .crashed ? -12 : 0))
            .animation(.spring(response: 0.22, dampingFraction: 0.7), value: state)
        }
    }

    private func legPair(time: TimeInterval) -> some View {
        let swing = sin(time * 14) * 8

        return HStack(spacing: 12) {
            Capsule()
                .fill(.white.opacity(0.85))
                .frame(width: 8, height: 24)
                .rotationEffect(.degrees(swing))
            Capsule()
                .fill(.white.opacity(0.85))
                .frame(width: 8, height: 24)
                .rotationEffect(.degrees(-swing))
        }
    }

    private var bodyColor: Color {
        switch state {
        case .running:
            return .cyan
        case .jumping:
            return .green
        case .sliding:
            return .mint
        case .crashed:
            return .red
        }
    }

    private var bodyHeight: CGFloat {
        state == .sliding ? 30 : 62
    }
}

#Preview {
    VStack(spacing: 24) {
        PlayerView(state: .running)
        PlayerView(state: .jumping)
        PlayerView(state: .sliding)
        PlayerView(state: .crashed)
    }
    .padding()
}
