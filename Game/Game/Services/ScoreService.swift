import Foundation

struct ScoreService {
    func updatedScore(currentScore: Int, deltaTime: TimeInterval, speedMultiplier: Double) -> Int {
        currentScore + Int((deltaTime * 18.0 * speedMultiplier).rounded())
    }
}
