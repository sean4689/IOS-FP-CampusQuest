import SwiftUI

struct GameView: View {
    var viewModel: GameViewModel

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ThemeBackgroundView(
                    theme: viewModel.selectedTheme,
                    offset: viewModel.backgroundOffset
                )

                ForEach(viewModel.coins) { coin in
                    CoinView()
                        .position(
                            x: laneX(for: coin.lane, width: geometry.size.width),
                            y: itemY(for: coin.progress, height: geometry.size.height)
                        )
                }

                ForEach(viewModel.obstacles) { obstacle in
                    ObstacleView(obstacle: obstacle)
                        .position(
                            x: laneX(for: obstacle.lane, width: geometry.size.width),
                            y: itemY(for: obstacle.progress, height: geometry.size.height)
                        )
                }

                PlayerView(state: viewModel.player.state)
                    .position(
                        x: laneX(for: viewModel.player.lane, width: geometry.size.width),
                        y: geometry.size.height * 0.84
                    )
                    .animation(.spring(response: 0.18, dampingFraction: 0.72), value: viewModel.player.lane)

                VStack(spacing: 12) {
                    hud
                    if viewModel.gameState != .playing {
                        themeSelector
                    }
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)

                if viewModel.gameState == .ready {
                    startOverlay
                }

                if viewModel.gameState == .paused {
                    pausedOverlay
                }

                if viewModel.gameState == .gameOver {
                    GameOverView(
                        score: viewModel.score,
                        bestScore: viewModel.bestScore,
                        restartAction: viewModel.restartGame
                    )
                }
            }
            .contentShape(Rectangle())
            .gesture(swipeGesture)
        }
        .ignoresSafeArea()
    }

    private var hud: some View {
        HStack(spacing: 12) {
            scoreBlock(title: "Score", value: viewModel.score, icon: "number")
            scoreBlock(title: "Coins", value: viewModel.coinCount, icon: "dollarsign.circle.fill")
            scoreBlock(title: "Best", value: viewModel.bestScore, icon: "crown.fill")

            Spacer(minLength: 8)

            Button {
                switch viewModel.gameState {
                case .playing:
                    viewModel.pauseGame()
                case .paused:
                    viewModel.resumeGame()
                case .ready:
                    viewModel.startGame()
                case .gameOver:
                    viewModel.restartGame()
                }
            } label: {
                Image(systemName: hudButtonIcon)
                    .font(.title3.weight(.semibold))
                    .frame(width: 42, height: 42)
            }
            .buttonStyle(.borderedProminent)
            .tint(.white.opacity(0.2))
        }
    }

    private var themeSelector: some View {
        HStack(spacing: 8) {
            ForEach(LevelTheme.allCases) { theme in
                Button {
                    viewModel.selectTheme(theme)
                } label: {
                    Label(theme.title, systemImage: theme.iconName)
                        .font(.caption.weight(.bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                }
                .buttonStyle(.borderedProminent)
                .tint(viewModel.selectedTheme == theme ? theme.secondaryColor : .white.opacity(0.18))
            }
        }
        .allowsHitTesting(viewModel.gameState != .playing)
    }

    private var startOverlay: some View {
        VStack(spacing: 18) {
            Image(systemName: viewModel.selectedTheme.iconName)
                .font(.system(size: 38, weight: .bold))
                .foregroundStyle(viewModel.selectedTheme.secondaryColor)

            Text("Runner")
                .font(.system(size: 42, weight: .bold))
                .foregroundStyle(.white)

            HStack(spacing: 18) {
                Image(systemName: "arrow.left.and.right")
                Image(systemName: "arrow.up")
                Image(systemName: "arrow.down")
                Image(systemName: "dollarsign.circle.fill")
            }
            .font(.title2.weight(.semibold))
            .foregroundStyle(.white.opacity(0.82))

            Button(action: viewModel.startGame) {
                Label("Start", systemImage: "play.fill")
                    .font(.headline)
                    .frame(width: 180)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(viewModel.selectedTheme.secondaryColor)
        }
        .padding(24)
        .background(.black.opacity(0.58), in: RoundedRectangle(cornerRadius: 8))
    }

    private var pausedOverlay: some View {
        Button(action: viewModel.resumeGame) {
            Label("Resume", systemImage: "play.fill")
                .font(.headline)
                .frame(width: 180)
                .padding(.vertical, 12)
        }
        .buttonStyle(.borderedProminent)
        .tint(viewModel.selectedTheme.secondaryColor)
    }

    private var hudButtonIcon: String {
        switch viewModel.gameState {
        case .playing:
            return "pause.fill"
        case .paused, .ready, .gameOver:
            return "play.fill"
        }
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                let width = value.translation.width
                let height = value.translation.height

                if abs(width) > abs(height) {
                    viewModel.handleAction(width < 0 ? .moveLeft : .moveRight)
                } else {
                    viewModel.handleAction(height < 0 ? .jump : .slide)
                }
            }
    }

    private func scoreBlock(title: String, value: Int, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Label(title, systemImage: icon)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white.opacity(0.68))
                .labelStyle(.titleAndIcon)
            Text("\(value)")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(minWidth: 56, alignment: .leading)
    }

    private func laneX(for lane: Int, width: CGFloat) -> CGFloat {
        let laneWidth = width / 3
        return laneWidth * CGFloat(lane + 1) + laneWidth / 2
    }

    private func itemY(for progress: CGFloat, height: CGFloat) -> CGFloat {
        height * progress
    }
}

#Preview {
    GameView(viewModel: GameViewModel())
}
