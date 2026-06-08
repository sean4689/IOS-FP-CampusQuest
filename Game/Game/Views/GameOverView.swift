import SwiftUI

struct GameOverView: View {
    let score: Int
    let bestScore: Int
    let restartAction: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Text("Game Over")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)

            VStack(spacing: 8) {
                Text("Score \(score)")
                    .font(.title2.weight(.semibold))
                Text("Best \(bestScore)")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .foregroundStyle(.white)

            Button(action: restartAction) {
                Label("Restart", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(.cyan)
        }
        .padding(24)
        .frame(maxWidth: 280)
        .background(.black.opacity(0.72), in: RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    GameOverView(score: 120, bestScore: 180) { }
        .padding()
        .background(.gray)
}
