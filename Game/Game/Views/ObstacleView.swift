import SwiftUI

struct ObstacleView: View {
    let obstacle: Obstacle

    var body: some View {
        ZStack {
            switch obstacle.type {
            case .block:
                RoundedRectangle(cornerRadius: 8)
                    .fill(.red)
                    .frame(width: 64, height: 64)
                    .overlay(
                        Image(systemName: "xmark")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(.white)
                    )
            case .lowBarrier:
                RoundedRectangle(cornerRadius: 8)
                    .fill(.orange)
                    .frame(width: 76, height: 24)
                    .overlay(
                        Image(systemName: "arrow.up")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                    )
            case .highBarrier:
                VStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.purple)
                        .frame(width: 76, height: 22)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.purple.opacity(0.55))
                        .frame(width: 58, height: 32)
                }
                .overlay(
                    Image(systemName: "arrow.down")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                        .offset(y: 6)
                )
            }
        }
        .shadow(color: .black.opacity(0.25), radius: 6, y: 4)
    }
}

#Preview {
    HStack(spacing: 24) {
        ObstacleView(obstacle: Obstacle(type: .block, lane: 0, progress: 0))
        ObstacleView(obstacle: Obstacle(type: .lowBarrier, lane: 0, progress: 0))
        ObstacleView(obstacle: Obstacle(type: .highBarrier, lane: 0, progress: 0))
    }
    .padding()
}
