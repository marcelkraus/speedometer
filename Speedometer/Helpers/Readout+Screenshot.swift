#if DEBUG
    import Foundation

    extension Readout {
        /// A fixed readout from the launch arguments, so the App Store screenshots show chosen values instead of live ones.
        /// The location comes as one `latitude,longitude`, since a negative value of its own would read as an argument.
        static var screenshot: Self? {
            let defaults = UserDefaults.standard
            guard let metersPerSecond = defaults.string(forKey: Key.screenshotSpeed).flatMap(Double.init),
                  let coordinates = defaults.string(forKey: Key.screenshotLocation)?.split(separator: ",").compactMap({ Double($0) }),
                  coordinates.count == 2
            else {
                return nil
            }

            return .speed(metersPerSecond: metersPerSecond, location: Location(latitude: coordinates[0], longitude: coordinates[1]))
        }
    }
#endif
