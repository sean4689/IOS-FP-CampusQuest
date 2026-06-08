import CoreGraphics
import Foundation

struct Coin: Identifiable, Equatable {
    let id = UUID()
    let lane: Int
    var progress: CGFloat
}
