import CoreLocation
@testable import Speedometer
import XCTest

class SpeedMeasurementTests: XCTestCase {
    private let expectedLocation = Location(latitude: 52.52, longitude: 13.405)

    func testLocationReadsItsSpeedAndLocation() {
        var measurement = SpeedMeasurement()

        let readout = measurement.readout(for: .location(makeLocation(speed: 12.5)))

        XCTAssertEqual(readout, .speed(metersPerSecond: 12.5, location: expectedLocation))
    }

    func testStationaryReadsZeroWithTheLastLocation() {
        var measurement = SpeedMeasurement()
        _ = measurement.readout(for: .location(makeLocation(speed: 12.5)))

        let readout = measurement.readout(for: .stationary(nil))

        XCTAssertEqual(readout, .speed(metersPerSecond: 0.0, location: expectedLocation))
    }

    func testStationaryWithoutAnEarlierLocationReadsZeroWithItsOwnLocation() {
        var measurement = SpeedMeasurement()
        _ = measurement.readout(for: .noSignal)

        let readout = measurement.readout(for: .stationary(makeLocation(speed: 0.0)))

        XCTAssertEqual(readout, .speed(metersPerSecond: 0.0, location: expectedLocation))
    }

    func testNoSignalReadsNoSignal() {
        var measurement = SpeedMeasurement()
        _ = measurement.readout(for: .location(makeLocation(speed: 12.5)))

        let readout = measurement.readout(for: .noSignal)

        XCTAssertEqual(readout, .noSignal)
    }

    func testPreciseLocationOffReadsPreciseLocationOff() {
        var measurement = SpeedMeasurement()
        _ = measurement.readout(for: .location(makeLocation(speed: 12.5)))

        let readout = measurement.readout(for: .preciseLocationOff)

        XCTAssertEqual(readout, .preciseLocationOff)
    }

    func testLocationAfterNoSignalRestoresTheSpeed() {
        var measurement = SpeedMeasurement()
        _ = measurement.readout(for: .noSignal)

        let readout = measurement.readout(for: .location(makeLocation(speed: 8.0)))

        XCTAssertEqual(readout, .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testLocationAfterPreciseLocationOffRestoresTheSpeed() {
        var measurement = SpeedMeasurement()
        _ = measurement.readout(for: .preciseLocationOff)

        let readout = measurement.readout(for: .location(makeLocation(speed: 8.0)))

        XCTAssertEqual(readout, .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testNegativeSpeedIsDropped() {
        var measurement = SpeedMeasurement()

        XCTAssertNil(measurement.readout(for: .location(makeLocation(speed: -0.01))))
        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 0.0))), .speed(metersPerSecond: 0.0, location: expectedLocation))
    }

    func testNegativeSpeedAccuracyIsDropped() {
        var measurement = SpeedMeasurement()

        XCTAssertNil(measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: -0.01))))
        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: 0.0))), .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testSpeedAccuracyAboveTwoMetersPerSecondIsDropped() {
        var measurement = SpeedMeasurement()

        XCTAssertNil(measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: 2.01))))
        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: 2.0))), .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testReadingOlderThanTwoSecondsIsDropped() {
        let now = Date(timeIntervalSinceReferenceDate: 1000.0)
        var measurement = SpeedMeasurement(now: { now })

        XCTAssertNil(measurement.readout(for: .location(makeLocation(speed: 8.0, timestamp: now.addingTimeInterval(-2.01)))))
        XCTAssertEqual(measurement.readout(for: .location(makeLocation(speed: 8.0, timestamp: now.addingTimeInterval(-2.0)))), .speed(metersPerSecond: 8.0, location: expectedLocation))
    }

    func testDroppedReadingKeepsTheLastLocationForStationary() {
        var measurement = SpeedMeasurement()
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0)))
        _ = measurement.readout(for: .location(makeLocation(speed: 8.0, speedAccuracy: 5.0, latitude: 48.137)))

        let readout = measurement.readout(for: .stationary(nil))

        XCTAssertEqual(readout, .speed(metersPerSecond: 0.0, location: expectedLocation))
    }
}

private extension SpeedMeasurementTests {
    func makeLocation(speed: CLLocationSpeed, speedAccuracy: CLLocationSpeedAccuracy = 0.5, latitude: CLLocationDegrees? = nil, timestamp: Date = Date()) -> CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: latitude ?? expectedLocation.latitude, longitude: expectedLocation.longitude),
            altitude: 0.0,
            horizontalAccuracy: 5.0,
            verticalAccuracy: 5.0,
            course: 0.0,
            courseAccuracy: 5.0,
            speed: speed,
            speedAccuracy: speedAccuracy,
            timestamp: timestamp
        )
    }
}
