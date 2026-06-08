import Foundation

struct Player {
    var lane: Int = 0
    var state: PlayerState = .running

    mutating func moveLeft() {
        lane = max(-1, lane - 1)
    }

    mutating func moveRight() {
        lane = min(1, lane + 1)
    }

    mutating func reset() {
        lane = 0
        state = .running
    }
}
