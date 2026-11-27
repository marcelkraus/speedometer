@testable import Speedometer
import XCTest

class SpeedAnimationTests: XCTestCase {
    func testWithoutElapsedTimeNothingMoves() {
        var animation = SpeedAnimation()
        animation.aim(at: 20.0)

        animation.advance(by: 0.0)

        XCTAssertEqual(animation.metersPerSecond, 0.0)
        XCTAssertFalse(animation.isSettled)
    }

    func testOneFrameMovesPartOfTheWay() {
        var animation = SpeedAnimation()
        animation.aim(at: 20.0)

        animation.advance(by: 1.0 / 60.0)

        XCTAssertGreaterThan(animation.metersPerSecond, 0.0)
        XCTAssertLessThan(animation.metersPerSecond, 20.0)
    }

    func testFramesNeverOvershootTheTarget() {
        var animation = SpeedAnimation()
        animation.jump(to: 30.0)
        animation.aim(at: 10.0)

        for _ in 0 ..< 600 {
            animation.advance(by: 1.0 / 60.0)

            XCTAssertGreaterThanOrEqual(animation.metersPerSecond, 10.0)
        }
    }

    func testFramesNearlyReachTheTargetWithinTwoSeconds() {
        var animation = SpeedAnimation()
        animation.aim(at: 20.0)

        for _ in 0 ..< 120 {
            animation.advance(by: 1.0 / 60.0)
        }

        XCTAssertEqual(animation.metersPerSecond, 20.0, accuracy: 0.5)
    }

    func testALongPauseArrivesAtTheTarget() {
        var animation = SpeedAnimation()
        animation.aim(at: 20.0)

        animation.advance(by: 60.0)

        XCTAssertEqual(animation.metersPerSecond, 20.0)
        XCTAssertTrue(animation.isSettled)
    }

    func testJumpSettlesAtOnce() {
        var animation = SpeedAnimation()
        animation.aim(at: 20.0)

        animation.jump(to: 5.0)

        XCTAssertEqual(animation.metersPerSecond, 5.0)
        XCTAssertTrue(animation.isSettled)
    }

    func testNoiseAtAStandstillStaysSettled() {
        var animation = SpeedAnimation()

        animation.aim(at: 0.3)

        XCTAssertEqual(animation.target, 0.0)
        XCTAssertTrue(animation.isSettled)
    }
}
