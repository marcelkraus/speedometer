import CoreLocation
@testable import Speedometer
import XCTest

class SpeedMeasurementTests: XCTestCase {
    private static let suiteName = "SpeedMeasurementTests"

    /// 0.001° of latitude at 52.52° N is about 111.2 m.
    private let segmentLength = 111.2
    private let expectedLocation = Location(latitude: 52.52, longitude: 13.405)
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()

        UserDefaults().removePersistentDomain(forName: Self.suiteName)
        defaults = UserDefaults(suiteName: Self.suiteName)
    }

    override func tearDown() {
        UserDefaults().removePersistentDomain(forName: Self.suiteName)

        super.tearDown()
    }

    func testLocationReadsItsSpeedAndLocation() {
        var measurement = SpeedMeasurement(defaults: defaults)

        let readout = measurement.readout(for: .location(makeLocation(speed: 12.5)))

        XCTAssertEqual(readout, .speed(metersPerSecond: 12.5, location: expectedLocation))
    }

    func testStationaryReadsZeroWithTheLastLocation() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .location(makeLocation(speed: 12.5)))

        let readout = measurement.readout(for: .stationary(nil))

        XCTAssertEqual(readout, .speed(metersPerSecond: 0.0, location: expectedLocation))
    }

    func testStationaryWithoutAnEarlierLocationReadsZeroWithItsOwnLocation() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .noSignal)

        let readout = measurement.readout(for: .stationary(makeLocation(speed: 0.0)))

        XCTAssertEqual(readout, .speed(metersPerSecond: 0.0, location: expectedLocation))
    }

    func testNoSignalReadsNoSignal() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .location(makeLocation(speed: 12.5)))

        let readout = measurement.readout(for: .noSignal)

        XCTAssertEqual(readout, .noSignal)
    }

    func testPreciseLocationOffReadsPreciseLocationOff() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .location(makeLocation(speed: 12.5)))

        let readout = measurement.readout(for: .preciseLocationOff)

        XCTAssertEqual(readout, .preciseLocationOff)
    }

    func testLocationAfterNoSignalRestoresTheSpeed() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .noSignal)

        let readout = measurement.readout(for: .location(makeLocation(speed: 8.0)))

        XCTAssertEqual(readout, .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testLocationAfterPreciseLocationOffRestoresTheSpeed() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .preciseLocationOff)

        let readout = measurement.readout(for: .location(makeLocation(speed: 8.0)))

        XCTAssertEqual(readout, .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testNegativeSpeedIsDropped() {
        var measurement = SpeedMeasurement(defaults: defaults)

        XCTAssertNil(measurement.readout(for: .location(makeLocation(speed: -0.01))))
        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 0.0))), .speed(metersPerSecond: 0.0, location: expectedLocation))
    }

    func testNegativeSpeedAccuracyIsDropped() {
        var measurement = SpeedMeasurement(defaults: defaults)

        XCTAssertNil(measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: -0.01))))
        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: 0.0))), .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testSpeedAccuracyAboveTwoMetersPerSecondIsDropped() {
        var measurement = SpeedMeasurement(defaults: defaults)

        XCTAssertNil(measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: 2.01))))
        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: 2.0))), .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testReadingOlderThanTwoSecondsIsDropped() {
        let now = Date(timeIntervalSinceReferenceDate: 1000.0)
        var measurement = SpeedMeasurement(defaults: defaults, now: { now })

        XCTAssertNil(measurement.readout(for: .location(makeLocation(speed: 8.0, timestamp: now.addingTimeInterval(-2.01)))))
        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 8.0, timestamp: now.addingTimeInterval(-2.0)))), .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testDroppedReadingKeepsTheLastLocationForStationary() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: 5.0, latitude: 48.137)))

        let readout = measurement.readout(for: .stationary(nil))

        XCTAssertEqual(readout, .speed(metersPerSecond: 0.0, location: expectedLocation))
    }

    func testReadoutTellsWhetherThePhoneMoves() {
        var measurement = SpeedMeasurement(defaults: defaults)

        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 0.51)))?.isMoving, true)
        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 0.5)))?.isMoving, false)
        XCTAssertEqual(measurement.readout(for: .stationary(nil))?.isMoving, false)
        XCTAssertNil(measurement.readout(for: .noSignal)?.isMoving)
        XCTAssertNil(measurement.readout(for: .preciseLocationOff)?.isMoving)
    }

    func testSegmentsBetweenMovingLocationsSum() {
        var measurement = SpeedMeasurement(defaults: defaults)

        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.520)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.521)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.522)))

        XCTAssertEqual(measurement.tripDistance, 2.0 * segmentLength, accuracy: 1.0)
    }

    func testNoiseAtAStandstillAddsNoDistance() {
        var measurement = SpeedMeasurement(defaults: defaults)

        _ = measurement.readout(for: .location(makeLocation(speed: 0.5, latitude: 52.520)))
        _ = measurement.readout(for: .location(makeLocation(speed: 0.5, latitude: 52.521)))

        XCTAssertEqual(measurement.tripDistance, 0.0)
    }

    func testSegmentFromALocationAtAStandstillAddsNoDistance() {
        var measurement = SpeedMeasurement(defaults: defaults)

        _ = measurement.readout(for: .location(makeLocation(speed: 0.5, latitude: 52.520)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.521)))

        XCTAssertEqual(measurement.tripDistance, 0.0)
    }

    func testInaccurateLocationAddsNoDistanceOnEitherSide() {
        var measurement = SpeedMeasurement(defaults: defaults)

        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.520)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, horizontalAccuracy: 20.01, latitude: 52.521)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.522)))

        XCTAssertEqual(measurement.tripDistance, 0.0)
    }

    func testLocationAccurateToTwentyMetersAddsDistance() {
        var measurement = SpeedMeasurement(defaults: defaults)

        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, horizontalAccuracy: 20.0, latitude: 52.520)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, horizontalAccuracy: 20.0, latitude: 52.521)))

        XCTAssertEqual(measurement.tripDistance, segmentLength, accuracy: 1.0)
    }

    func testStationaryLocationIsKeptOutOfTheTripDistance() {
        var measurement = SpeedMeasurement(defaults: defaults)

        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.520)))
        _ = measurement.readout(for: .stationary(makeLocation(speed: 0.0, latitude: 52.530)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.521)))

        XCTAssertEqual(measurement.tripDistance, segmentLength, accuracy: 1.0)
    }

    func testDroppedReadingIsKeptOutOfTheTripDistance() {
        var measurement = SpeedMeasurement(defaults: defaults)

        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.520)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: 5.0, latitude: 52.530)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.521)))

        XCTAssertEqual(measurement.tripDistance, segmentLength, accuracy: 1.0)
    }

    func testSegmentBridgesNoSignalAndPreciseLocationOff() {
        var measurement = SpeedMeasurement(defaults: defaults)

        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.520)))
        _ = measurement.readout(for: .noSignal)
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.521)))
        _ = measurement.readout(for: .preciseLocationOff)
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.522)))

        XCTAssertEqual(measurement.tripDistance, 2.0 * segmentLength, accuracy: 1.0)
    }

    func testTripDistancePersistsAndANewInstanceStartsANewSegment() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.520)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.521)))

        var relaunchedMeasurement = SpeedMeasurement(defaults: defaults)
        XCTAssertEqual(relaunchedMeasurement.tripDistance, segmentLength, accuracy: 1.0)

        _ = relaunchedMeasurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.530)))
        XCTAssertEqual(relaunchedMeasurement.tripDistance, segmentLength, accuracy: 1.0)

        _ = relaunchedMeasurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.531)))
        XCTAssertEqual(relaunchedMeasurement.tripDistance, 2.0 * segmentLength, accuracy: 1.0)
    }

    func testResetSetsTheTripDistanceToZero() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.520)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.521)))

        measurement.resetTripDistance()

        XCTAssertEqual(measurement.tripDistance, 0.0)
        XCTAssertEqual(SpeedMeasurement(defaults: defaults).tripDistance, 0.0)
    }

    func testFirstLocationAfterAResetAddsNoDistance() {
        var measurement = SpeedMeasurement(defaults: defaults)
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.520)))

        measurement.resetTripDistance()
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, latitude: 52.521)))

        XCTAssertEqual(measurement.tripDistance, 0.0)
    }
}

private extension SpeedMeasurementTests {
    func makeLocation(speed: CLLocationSpeed, speedAccuracy: CLLocationSpeedAccuracy = 0.5, horizontalAccuracy: CLLocationAccuracy = 5.0, latitude: CLLocationDegrees? = nil, timestamp: Date = Date()) -> CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: latitude ?? expectedLocation.latitude, longitude: expectedLocation.longitude),
            altitude: 0.0,
            horizontalAccuracy: horizontalAccuracy,
            verticalAccuracy: 5.0,
            course: 0.0,
            courseAccuracy: 5.0,
            speed: speed,
            speedAccuracy: speedAccuracy,
            timestamp: timestamp
        )
    }
}
