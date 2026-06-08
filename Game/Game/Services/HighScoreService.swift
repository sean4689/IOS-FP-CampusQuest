import Foundation

struct HighScoreService {
    private let bestScoreKey = "runner.bestScore"

    func loadBestScore() -> Int {
        UserDefaults.standard.integer(forKey: bestScoreKey)
    }

    func saveBestScore(_ score: Int) {
        UserDefaults.standard.set(score, forKey: bestScoreKey)
    }
}
