import Foundation
import Observation

@MainActor
@Observable
final class GameViewModel {
    var gameState: GameState = .ready
    var player = Player()
    var obstacles: [Obstacle] = []
    var coins: [Coin] = []
    var score = 0
    var coinCount = 0
    var bestScore: Int
    var speedMultiplier = 1.0
    var backgroundOffset: Double = 0
    var selectedTheme: LevelTheme = .city

    @ObservationIgnored private let gameLoopService = GameLoopService()
    @ObservationIgnored private let collisionService = CollisionService()
    @ObservationIgnored private let scoreService = ScoreService()
    @ObservationIgnored private let highScoreService = HighScoreService()
    @ObservationIgnored private var actionResetTask: Task<Void, Never>?
    @ObservationIgnored private var obstacleSpawnTimer: TimeInterval = 0
    @ObservationIgnored private var coinSpawnTimer: TimeInterval = 0
    @ObservationIgnored private var elapsedTime: TimeInterval = 0

    init() {
        bestScore = highScoreService.loadBestScore()
    }

    func startGame() {
        resetGame()
        gameState = .playing
        gameLoopService.start { [weak self] deltaTime in
            self?.update(deltaTime: deltaTime)
        }
    }

    func restartGame() {
        startGame()
    }

    func pauseGame() {
        guard gameState == .playing else { return }
        gameState = .paused
        gameLoopService.stop()
    }

    func resumeGame() {
        guard gameState == .paused else { return }
        gameState = .playing
        gameLoopService.start { [weak self] deltaTime in
            self?.update(deltaTime: deltaTime)
        }
    }

    func selectTheme(_ theme: LevelTheme) {
        guard gameState != .playing else { return }
        selectedTheme = theme
    }

    func handleAction(_ action: PlayerAction) {
        guard gameState == .playing else { return }

        switch action {
        case .moveLeft:
            player.moveLeft()
        case .moveRight:
            player.moveRight()
        case .jump:
            setTemporaryPlayerState(.jumping, duration: 0.65)
        case .slide:
            setTemporaryPlayerState(.sliding, duration: 0.55)
        }
    }

    private func update(deltaTime: TimeInterval) {
        guard gameState == .playing else { return }

        elapsedTime += deltaTime
        obstacleSpawnTimer += deltaTime
        coinSpawnTimer += deltaTime
        speedMultiplier = min(2.4, 1.0 + elapsedTime / 45.0)
        backgroundOffset += deltaTime * 180 * speedMultiplier
        score = scoreService.updatedScore(
            currentScore: score,
            deltaTime: deltaTime,
            speedMultiplier: speedMultiplier
        )

        moveWorldItems(deltaTime: deltaTime)
        spawnObstacleIfNeeded()
        spawnCoinIfNeeded()
        collectCoinsIfNeeded()

        if collisionService.hasCollision(player: player, obstacles: obstacles) {
            endGame()
        }
    }

    private func resetGame() {
        actionResetTask?.cancel()
        player.reset()
        obstacles = []
        coins = []
        score = 0
        coinCount = 0
        speedMultiplier = 1.0
        backgroundOffset = 0
        obstacleSpawnTimer = 0
        coinSpawnTimer = 0
        elapsedTime = 0
    }

    private func moveWorldItems(deltaTime: TimeInterval) {
        let movement = CGFloat(deltaTime * 0.42 * speedMultiplier)

        obstacles = obstacles
            .map { obstacle in
                var movedObstacle = obstacle
                movedObstacle.progress += movement
                return movedObstacle
            }
            .filter { $0.progress <= 1.12 }

        coins = coins
            .map { coin in
                var movedCoin = coin
                movedCoin.progress += movement
                return movedCoin
            }
            .filter { $0.progress <= 1.12 }
    }

    private func spawnObstacleIfNeeded() {
        let spawnInterval = max(0.78, 1.25 - elapsedTime / 55.0)
        guard obstacleSpawnTimer >= spawnInterval else { return }

        obstacleSpawnTimer = 0
        let lanes = [-1, 0, 1]
        let lane = lanes.randomElement() ?? 0
        let obstacle = Obstacle(
            type: ObstacleType.allCases.randomElement() ?? .block,
            lane: lane,
            progress: -0.08
        )
        obstacles.append(obstacle)
    }

    private func spawnCoinIfNeeded() {
        let spawnInterval = max(0.45, 0.85 - elapsedTime / 90.0)
        guard coinSpawnTimer >= spawnInterval else { return }

        coinSpawnTimer = 0
        let lanes = [-1, 0, 1]
        let lane = lanes.randomElement() ?? 0
        let hasNearObstacle = obstacles.contains { obstacle in
            obstacle.lane == lane && obstacle.progress < 0.18
        }
        guard !hasNearObstacle else { return }

        coins.append(Coin(lane: lane, progress: -0.08))
    }

    private func collectCoinsIfNeeded() {
        let collectableCoins = coins.filter { coin in
            coin.lane == player.lane && coin.progress >= 0.78 && coin.progress <= 0.94
        }
        guard !collectableCoins.isEmpty else { return }

        coinCount += collectableCoins.count
        score += collectableCoins.count * 25
        let collectedIDs = Set(collectableCoins.map(\.id))
        coins.removeAll { collectedIDs.contains($0.id) }
    }

    private func setTemporaryPlayerState(_ state: PlayerState, duration: TimeInterval) {
        guard player.state != .crashed else { return }

        actionResetTask?.cancel()
        player.state = state

        actionResetTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                guard self?.gameState == .playing else { return }
                self?.player.state = .running
            }
        }
    }

    private func endGame() {
        player.state = .crashed
        gameState = .gameOver
        if score > bestScore {
            bestScore = score
            highScoreService.saveBestScore(score)
        }
        actionResetTask?.cancel()
        gameLoopService.stop()
    }
}
