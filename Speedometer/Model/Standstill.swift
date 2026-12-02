/// How long the phone has stood still or shown no speed, which ends counting in the background.
struct Standstill {
    /// Long enough to wait out a red light without losing the rest of the trip.
    static let limit: Duration = .seconds(150)

    private var isWithoutSpeed = false
    private var start: ContinuousClock.Instant?

    var end: ContinuousClock.Instant? {
        start.map { $0 + Self.limit }
    }

    func hasEnded(at now: ContinuousClock.Instant) -> Bool {
        end.map { now >= $0 } ?? false
    }

    mutating func track(_ readout: Readout, at now: ContinuousClock.Instant) {
        switch readout.isMoving {
        case nil:
            // Without a speed a tunnel looks like a parking garage, so the standstill counts anew from the loss.
            if isWithoutSpeed == false {
                isWithoutSpeed = true
                start = now
            }
        case false:
            start = start ?? now
        case true:
            isWithoutSpeed = false
            start = nil
        }
    }
}
