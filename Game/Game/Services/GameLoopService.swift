import Foundation

@MainActor
final class GameLoopService {
    private var task: Task<Void, Never>?

    func start(onTick: @MainActor @escaping (TimeInterval) -> Void) {
        stop()

        task = Task {
            let frameDuration: UInt64 = 33_000_000
            let deltaTime: TimeInterval = 0.033

            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: frameDuration)
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    onTick(deltaTime)
                }
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
    }

    deinit {
        task?.cancel()
    }
}
