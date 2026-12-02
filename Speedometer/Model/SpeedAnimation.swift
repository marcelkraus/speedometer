import Foundation

struct SpeedAnimation {
    private static let settleThreshold = 0.01

    /// The speed reads 0 up to this value, so noise at a standstill must not keep the animation running.
    private static let standstill = 0.5

    private static let timeConstant: TimeInterval = 0.45

    private(set) var metersPerSecond = 0.0

    private(set) var target = 0.0

    var isSettled: Bool {
        metersPerSecond == target
    }

    mutating func advance(by elapsed: TimeInterval) {
        guard elapsed > 0.0 else {
            return
        }

        metersPerSecond += (target - metersPerSecond) * (1.0 - exp(-elapsed / Self.timeConstant))

        if abs(target - metersPerSecond) < Self.settleThreshold {
            metersPerSecond = target
        }
    }

    mutating func aim(at metersPerSecond: Double) {
        target = metersPerSecond > Self.standstill ? metersPerSecond : 0.0
    }

    mutating func jump(to metersPerSecond: Double) {
        aim(at: metersPerSecond)
        self.metersPerSecond = target
    }
}
