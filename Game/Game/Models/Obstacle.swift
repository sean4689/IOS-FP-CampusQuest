import CoreGraphics
import Foundation

struct Obstacle: Identifiable, Equatable {
    let id = UUID()
    let type: ObstacleType
    let lane: Int
    var progress: CGFloat
}
