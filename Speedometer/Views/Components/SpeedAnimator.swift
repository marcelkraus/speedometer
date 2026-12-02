import UIKit

class SpeedAnimator {
    private static let frameRateRange = CAFrameRateRange(minimum: 30.0, maximum: 60.0, preferred: 60.0)

    private var animation = SpeedAnimation()

    private var displayLink: CADisplayLink?

    private var lastFrameTimestamp: CFTimeInterval?

    private let showFrame: (Double) -> Void

    init(showFrame: @escaping (Double) -> Void) {
        self.showFrame = showFrame
    }

    var metersPerSecond: Double {
        animation.metersPerSecond
    }

    func animate(to metersPerSecond: Double) {
        // Without motion, or in the background where no frame is drawn, the speed goes straight to the reading.
        guard UIAccessibility.isReduceMotionEnabled == false, UIApplication.shared.applicationState == .active else {
            jump(to: metersPerSecond)

            return
        }

        animation.aim(at: metersPerSecond)

        if animation.isSettled == false {
            startDisplayLink()
        }
    }

    func jump(to metersPerSecond: Double) {
        stopDisplayLink()
        animation.jump(to: metersPerSecond)
        showFrame(animation.metersPerSecond)
    }
}

// MARK: - Private Methods

private extension SpeedAnimator {
    func startDisplayLink() {
        guard displayLink == nil else {
            return
        }

        let displayLink = CADisplayLink(target: self, selector: #selector(showNextFrame))
        displayLink.preferredFrameRateRange = Self.frameRateRange
        displayLink.add(to: .main, forMode: .common)
        self.displayLink = displayLink
    }

    func stopDisplayLink() {
        displayLink?.invalidate()
        displayLink = nil
        lastFrameTimestamp = nil
    }
}

// MARK: - Obj-C Selectors

@objc private extension SpeedAnimator {
    func showNextFrame(_ displayLink: CADisplayLink) {
        animation.advance(by: displayLink.timestamp - (lastFrameTimestamp ?? displayLink.timestamp))
        lastFrameTimestamp = displayLink.timestamp
        showFrame(animation.metersPerSecond)

        if animation.isSettled {
            stopDisplayLink()
        }
    }
}
