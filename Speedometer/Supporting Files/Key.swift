import Foundation

enum Key {
    static let appStartCounter = "app_start_counter"
    static let selectedUnit = "unit"
    static let selectedTheme = "theme"
    static let tripDistance = "trip_distance"
}

#if DEBUG
    extension Key {
        static let screenshotLocation = "screenshotLocation"
        static let screenshotSpeed = "screenshotSpeed"
    }
#endif
