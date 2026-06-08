import SwiftUI

struct CoinView: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let pulse = sin(timeline.date.timeIntervalSinceReferenceDate * 6)

            ZStack {
                Circle()
                    .fill(.yellow)
                    .frame(width: 30, height: 30)
                    .shadow(color: .yellow.opacity(0.45), radius: 8)

                Circle()
                    .stroke(.white.opacity(0.8), lineWidth: 3)
                    .frame(width: 20, height: 20)

                Text("$")
                    .font(.caption.weight(.black))
                    .foregroundStyle(.orange)
            }
            .scaleEffect(1 + pulse * 0.08)
        }
    }
}

#Preview {
    CoinView()
        .padding()
        .background(.black)
}
