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

    /// `nil` when the readout says nothing about movement.
    var isMoving: Bool? {
        guard case let .speed(metersPerSecond, _) = self else {
            return nil
        }

        return metersPerSecond > SpeedMeasurement.minimumCountedSpeed
    }
}

struct SpeedMeasurement {
    private static let maximumAge: TimeInterval = 2.0
    private static let maximumCountedHorizontalAccuracy: CLLocationAccuracy = 20.0
    private static let maximumSpeedAccuracy: CLLocationSpeedAccuracy = 2.0
    static let minimumCountedSpeed: CLLocationSpeed = 0.5

    private let defaults: UserDefaults
    private let now: () -> Date
    private var lastLocation: Location?
    private var lastAcceptedLocation: CLLocation?

    var tripDistance: CLLocationDistance {
        defaults.double(forKey: Key.tripDistance)
    }

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
    }

    /// A dropped reading returns `nil`, so the screen keeps the last readout.
    mutating func readout(for update: LocationUpdate) -> Readout? {
        switch update {
        case let .location(location):
            guard isValid(location) else {
                return nil
            }

            remember(location)
            countTripDistance(to: location)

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

    mutating func resetTripDistance() {
        defaults.set(0.0, forKey: Key.tripDistance)
        lastAcceptedLocation = nil
    }
}

// MARK: - Private Methods

private extension SpeedMeasurement {
    func isValid(_ location: CLLocation) -> Bool {
        location.speed >= 0.0
            && (0.0 ... Self.maximumSpeedAccuracy).contains(location.speedAccuracy)
            && now().timeIntervalSince(location.timestamp) <= Self.maximumAge
    }

    func isCounted(_ location: CLLocation) -> Bool {
        (0.0 ... Self.maximumCountedHorizontalAccuracy).contains(location.horizontalAccuracy)
            && location.speed > Self.minimumCountedSpeed
    }

    mutating func remember(_ location: CLLocation) {
        lastLocation = Location(location)
    }

    mutating func countTripDistance(to location: CLLocation) {
        if let lastAcceptedLocation, isCounted(lastAcceptedLocation), isCounted(location) {
            defaults.set(tripDistance + location.distance(from: lastAcceptedLocation), forKey: Key.tripDistance)
        }

        lastAcceptedLocation = location
    }
}
