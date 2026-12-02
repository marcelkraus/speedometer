import Foundation

enum Unit: String, CaseIterable {
    case kilometersPerHour = "km/h"
    case milesPerHour = "mph"
    case metersPerSecond = "m/s"
    case knots = "kn"
    case split500 = "min./500m"

    static var selected: Self {
        // A faulty migration can leave an Int behind.
        guard let unitIdentifier = UserDefaults.standard.string(forKey: Key.selectedUnit) else {
            return .default
        }

        // The stored unit may have been removed since.
        guard let unit = Unit(rawValue: unitIdentifier) else {
            return .default
        }

        return unit
    }

    var next: Self {
        let units = Unit.allCases

        let index = units.firstIndex(of: self)! + 1
        let unit = (index < units.count) ? units[index] : units.first!
        UserDefaults.standard.set(unit.rawValue, forKey: Key.selectedUnit)

        return unit
    }

    func localizedTripDistance(for meters: Double, locale: Locale = .current) -> String {
        let formatter = MeasurementFormatter()
        formatter.locale = locale
        formatter.unitOptions = .providedUnit
        formatter.numberFormatter.minimumFractionDigits = 1
        formatter.numberFormatter.maximumFractionDigits = 1

        return formatter.string(from: Measurement(value: meters, unit: UnitLength.meters).converted(to: lengthUnit))
    }

    func calculateSpeed(for speedProvidedByDevice: Double) -> Double {
        guard speedProvidedByDevice > 0.5 else {
            return 0
        }

        switch self {
        case .kilometersPerHour:
            return speedProvidedByDevice * 3.6
        case .milesPerHour:
            return speedProvidedByDevice * 2.23694
        case .metersPerSecond:
            return speedProvidedByDevice * 1.0
        case .knots:
            return speedProvidedByDevice * 1.943844
        case .split500:
            return (500 / (speedProvidedByDevice * 60)) * 60
        }
    }

    func calculateFillment(for speedProvidedByDevice: Double) -> Double {
        let maximumFillment = self == .split500 ? 7.00000 : 66.66667
        let fillment = ((speedProvidedByDevice * 100) / maximumFillment) * 0.01

        guard fillment > 0.0 else {
            return 0.0
        }

        guard fillment < 1.0 else {
            return 1.0
        }

        return fillment
    }

    func localizedString(for speed: Double) -> String {
        if self == .split500 {
            let formatter = DateComponentsFormatter()
            formatter.unitsStyle = .positional
            formatter.allowedUnits = [.minute, .second]
            formatter.zeroFormattingBehavior = [.pad]

            var string = formatter.string(from: speed) ?? "00:00"

            if string.count == 5 && string.first == "0" {
                string.remove(at: string.startIndex)
            }

            return string
        }

        return String(format: "%.0f", speed)
    }

    private static var `default`: Self {
        Locale.current.measurementSystem == .metric ? .kilometersPerHour : .milesPerHour
    }

    private var lengthUnit: UnitLength {
        switch self {
        case .kilometersPerHour, .metersPerSecond, .split500:
            .kilometers
        case .milesPerHour:
            .miles
        case .knots:
            .nauticalMiles
        }
    }
}
