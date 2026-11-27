@testable import Speedometer
import XCTest

class UnitTests: XCTestCase {
    func testUnitAbbreviation() {
        let unit = Unit.kilometersPerHour

        XCTAssertEqual(unit.rawValue, "km/h")
    }

    func testUnitSpeedCalculationRespectsMinimumValue() {
        let unit = Unit.milesPerHour

        XCTAssertEqual(unit.calculateSpeed(for: 0.49), 0.0)
    }

    func testUnitSpeedCalculationReturnsValidSpeed() {
        let unit = Unit.kilometersPerHour

        XCTAssertEqual(unit.calculateSpeed(for: 1.0), 3.6)
    }

    func testMilesPerHourIsNextUnitAfterKilometersPerHour() {
        let unit = Unit.kilometersPerHour

        let nextUnit = unit.next

        XCTAssertEqual(nextUnit, Unit.milesPerHour)
    }

    func testMetersPerSecondIsNextUnitAfterMilesPerHour() {
        let unit = Unit.milesPerHour

        let nextUnit = unit.next

        XCTAssertEqual(nextUnit, Unit.metersPerSecond)
    }

    func testKnotsIsNextUnitAfterMetersPerSecond() {
        let unit = Unit.metersPerSecond

        let nextUnit = unit.next

        XCTAssertEqual(nextUnit, Unit.knots)
    }

    func testSplit500IsNextUnitAfterKnots() {
        let unit = Unit.knots

        let nextUnit = unit.next

        XCTAssertEqual(nextUnit, Unit.split500)
    }

    func testKilometersPerHourIsNextUnitAfterSplit500() {
        let unit = Unit.split500

        let nextUnit = unit.next

        XCTAssertEqual(nextUnit, Unit.kilometersPerHour)
    }

    func testKnotsSpeed() {
        let unit = Unit.knots

        XCTAssertEqual(unit.calculateSpeed(for: 10.0), 19.43844, accuracy: 0.000001)
    }

    func testConvertedSpeed() {
        let unit = Unit.kilometersPerHour
        let speed = unit.calculateSpeed(for: 10)

        XCTAssertEqual(speed, 36)
    }

    func testTripDistanceInKilometersForKilometersPerHourMetersPerSecondAndSplit() {
        let german = Locale(identifier: "de_DE")

        XCTAssertEqual(Unit.kilometersPerHour.localizedTripDistance(for: 12345.0, locale: german), "12,3 km")
        XCTAssertEqual(Unit.metersPerSecond.localizedTripDistance(for: 12345.0, locale: german), "12,3 km")
        XCTAssertEqual(Unit.split500.localizedTripDistance(for: 12345.0, locale: german), "12,3 km")
    }

    func testTripDistanceInMilesForMilesPerHour() {
        XCTAssertEqual(Unit.milesPerHour.localizedTripDistance(for: 16093.44, locale: Locale(identifier: "en_US")), "10.0 mi")
    }

    func testTripDistanceInNauticalMilesForKnots() {
        XCTAssertEqual(Unit.knots.localizedTripDistance(for: 1852.0, locale: Locale(identifier: "en_US")), "1.0 nmi")
    }
}
