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
}

private extension SpeedMeasurementTests {
    func makeLocation(speed: CLLocationSpeed) -> CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: expectedLocation.latitude, longitude: expectedLocation.longitude),
            altitude: 0.0,
            horizontalAccuracy: 5.0,
            verticalAccuracy: 5.0,
            course: 0.0,
            courseAccuracy: 5.0,
            speed: speed,
            speedAccuracy: 0.5,
            timestamp: Date()
        )
    }
}
