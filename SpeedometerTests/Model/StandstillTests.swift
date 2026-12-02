@testable import Speedometer
import XCTest

class StandstillTests: XCTestCase {
    private let start = ContinuousClock.now
    private let moving = Readout.speed(metersPerSecond: 12.5, location: nil)
    private let stopped = Readout.speed(metersPerSecond: 0.0, location: nil)

    func testMovingHasNoEnd() {
        var standstill = Standstill()

        standstill.track(moving, at: start)

        XCTAssertNil(standstill.end)
        XCTAssertFalse(standstill.hasEnded(at: start + .seconds(1000)))
    }

    func testStandstillEndsAfterTheLimit() {
        var standstill = Standstill()

        standstill.track(stopped, at: start)
        standstill.track(stopped, at: start + .seconds(60))

        XCTAssertFalse(standstill.hasEnded(at: start + .seconds(149)))
        XCTAssertTrue(standstill.hasEnded(at: start + .seconds(150)))
    }

    func testMovingAgainClearsTheStandstill() {
        var standstill = Standstill()

        standstill.track(stopped, at: start)
        standstill.track(moving, at: start + .seconds(100))

        XCTAssertNil(standstill.end)
    }

    func testSignalLossAfterStandstillCountsAnewFromTheLoss() {
        var standstill = Standstill()

        standstill.track(stopped, at: start)
        standstill.track(.noSignal, at: start + .seconds(120))

        XCTAssertFalse(standstill.hasEnded(at: start + .seconds(200)))
        XCTAssertTrue(standstill.hasEnded(at: start + .seconds(270)))
    }

    func testRepeatedSignalLossKeepsTheFirstLoss() {
        var standstill = Standstill()

        standstill.track(.noSignal, at: start)
        standstill.track(.noSignal, at: start + .seconds(100))
        standstill.track(.preciseLocationOff, at: start + .seconds(120))

        XCTAssertFalse(standstill.hasEnded(at: start + .seconds(149)))
        XCTAssertTrue(standstill.hasEnded(at: start + .seconds(150)))
    }

    func testStandstillReadingBetweenSignalLossesKeepsTheFirstLoss() {
        var standstill = Standstill()

        standstill.track(.noSignal, at: start)
        standstill.track(stopped, at: start + .seconds(50))
        standstill.track(.noSignal, at: start + .seconds(100))

        XCTAssertFalse(standstill.hasEnded(at: start + .seconds(149)))
        XCTAssertTrue(standstill.hasEnded(at: start + .seconds(150)))
    }

    func testMovingAfterPreciseLocationOffClearsTheStandstill() {
        var standstill = Standstill()

        standstill.track(.preciseLocationOff, at: start)
        standstill.track(moving, at: start + .seconds(100))

        XCTAssertNil(standstill.end)
    }

    func testMovingBetweenSignalLossesCountsAnewFromTheNextLoss() {
        var standstill = Standstill()

        standstill.track(.noSignal, at: start)
        standstill.track(moving, at: start + .seconds(100))
        standstill.track(.noSignal, at: start + .seconds(120))

        XCTAssertFalse(standstill.hasEnded(at: start + .seconds(200)))
        XCTAssertTrue(standstill.hasEnded(at: start + .seconds(270)))
    }
}
