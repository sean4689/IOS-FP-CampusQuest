import Foundation

enum ObstacleType: CaseIterable {
    case block
    case lowBarrier
    case highBarrier

    var title: String {
        switch self {
        case .block:
            return "Block"
        case .lowBarrier:
            return "Jump"
        case .highBarrier:
            return "Slide"
        }
    }
}
