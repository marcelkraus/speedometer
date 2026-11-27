import CoreLocation

enum LocationUpdate {
    case location(CLLocation)
    case noSignal
    case preciseLocationOff
    case stationary(CLLocation?)

    /// The first matching flag wins: Precise Location off holds even without a signal.
    init?(_ update: CLLocationUpdate) {
        if update.accuracyLimited {
            self = .preciseLocationOff
        } else if update.locationUnavailable {
            self = .noSignal
        } else if update.stationary {
            self = .stationary(update.location)
        } else if let location = update.location {
            self = .location(location)
        } else {
            return nil
        }
    }
}

enum Readout: Equatable {
    case noSignal
    case preciseLocationOff
    case speed(metersPerSecond: Double, location: Location?)
}

struct SpeedMeasurement {
    private var lastLocation: Location?

    mutating func readout(for update: LocationUpdate) -> Readout {
        switch update {
        case let .location(location):
            remember(location)

            return .speed(metersPerSecond: location.speed, location: lastLocation)
        case .noSignal:
            return .noSignal
        case .preciseLocationOff:
            return .preciseLocationOff
        case let .stationary(location):
            if let location {
                remember(location)
            }

            return .speed(metersPerSecond: 0.0, location: lastLocation)
        }
    }
}

// MARK: - Private Methods

private extension SpeedMeasurement {
    mutating func remember(_ location: CLLocation) {
        lastLocation = Location(location)
    }
}
