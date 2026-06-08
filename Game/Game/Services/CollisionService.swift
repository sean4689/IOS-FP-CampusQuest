import Foundation

struct CollisionService {
    func hasCollision(player: Player, obstacles: [Obstacle]) -> Bool {
        obstacles.contains { obstacle in
            guard obstacle.lane == player.lane else { return false }
            guard obstacle.progress >= 0.78 && obstacle.progress <= 0.92 else { return false }

            switch obstacle.type {
            case .block:
                return true
            case .lowBarrier:
                return player.state != .jumping
            case .highBarrier:
                return player.state != .sliding
            }
        }
    }
}
