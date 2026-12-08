# CHANGELOG

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## Unreleased

## [Version 1.6.1] - Pending release

### Changed

- Updated the screenshots for the App Store listing

## [Version 1.6] - 2026-12-02

### Added

- Added a No signal notice that replaces the speed with “–” while the phone has no usable location
- Added a Precise Location off notice that replaces the speed with “–” while only an approximate location is allowed
- Added a trip distance below the location that keeps counting in the background and with the screen locked until it is reset
- Added an end to background counting after 150 seconds at a standstill or without a speed, so the app stops using location once a trip is over but keeps counting through a red light

### Changed

- Changed the gauge to glide between readings, with round ends, a gradient and ticks, and the speed to count up and down with it in rounded digits of fixed width
- Set minimum iOS version to iOS 18.0
- Updated the screenshots for the App Store listing

### Fixed

- Fixed the knots value, which was slightly too high
- Fixed the speed showing invalid, inaccurate or stale readings; it keeps the last valid value instead
- Fixed the texts for denied and restricted location access, which were swapped and pointed to outdated settings

## [Version 1.5] - 2026-11-07

### Added

- Added a privacy manifest

### Changed

- Updated the app imprint to the krausgebaut brand, incl. the VAT ID and the current contact data
- Replaced RevenueCat with StoreKit 2, so the app no longer talks to any third party; tips from earlier versions keep unlocking the themes

### Fixed

- Fixed the review dialog never appearing
- Fixed the app failing to launch when built with the iOS 27 SDK by adopting the scene life cycle

## [Version 1.4] - 2026-03-08

### Changed

- Updated the app imprint to match my other apps
- Migrated to new String Catalogs for localization
- Set minimum iOS version to iOS 17.6
- Updated RevenueCat SDK to version 5.60.0, incl. new transaction handling

### Fixed

- Fixed Xcode warnings

## [Version 1.3.1] - 2022-08-25

### Changed

- Set minimum iOS version to iOS 13.0
- Switched to automatic signing
- Updated project to remove all warnings with Xcode 13.4.1
- Updated RevenueCat SDK to version 4.5.1
- Updated some copywriting

## [Version 1.3] - 2020-10-03

### Added

- Added support for iOS Dark Mode
- Added three more color schemes with alternate app icons (after an optional tip)

### Changed

- Replaced Apple In-App purchase logic with RevenueCat In-App purchase logic

## [Version 1.2.1] - 2020-08-10

### Fixed

- Fixed a possible crash while fetching the selected `Unit` using the string based identifier from `UserDefaults`

## [Version 1.2] - 2020-06-08

### Added

- Added new unit "split500" ("min./500m")
- Added the tip jar on the new settings screen

### Changed

- Updated the authors address
- Updated the imprint screen to a scrollable settings screen
- Updated the models to make calculations for new unit possible
- Updated the project structure

## [Version 1.1.1] - 2019-07-29

### Added

- Added the review dialog if applicable (this was erroneously removed with v1.1)

## [Version 1.1] - 2019-04-25

### Changed

- Reduced the usage of `CLLocationManager` instances to one
- Migrated the "Massive View Controllers" to a container-based approach with smaller view controllers, based on the ["A Better MVC"](https://davedelong.com/blog/2017/11/06/a-better-mvc-part-1-the-problems/) series of Dave DeLong
- Migrated the project to use code instead of Storyboard and Interface Builder

### Removed

- Removed the "speed limiter" feature

## [Version 1.0.1] - 2018-07-30

### Added

- Made default unit dependent of usage of metric system

### Changed

- Changed amount of required sessions between requests of rating dialogs
- Changed styling of imprint screen
- Changed `minimumHorizontalAccuracy` value for `CLLocationManager`
- Changed project architecture to use Storyboard and Interface Builder

## [Version 1.0] - 2018-07-01

### Added

- Added "coordinates" feature
- Added "speed limiter" feature
- Added "knots" as fourth unit of speed
- Added visualization (half circle) of current speed

### Changed

- Changed styling of all screens

## [Version 1.0-RC1] - Unreleased

This version was submitted for review, but never passed the review. The App Store team gave feedback that the app was too simple (useless?) at that time.
