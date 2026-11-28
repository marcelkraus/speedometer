# Speedometer

An iPhone app that shows how fast the phone moves, in the unit the user picks, and where it is. It is free on the App Store (ID 1361655713, bundle ID `de.marcelkraus.speedometer`) as “Speedometer” in English and “Tacho” in German; a tip unlocks the other themes. The app stays on sale and gets bug fixes and maintenance only, no new features.

## Agent skills

### Issue tracker

Issues and specs live as local markdown files under `.scratch/`, ideas in `.scratch/idea-workshop.md`; none of them go to GitHub. See `docs/agents/issue-tracker.md`.

### Triage labels

The five canonical roles, each label equal to its name. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repository root. See `docs/agents/domain.md`.

## Code

The app uses Apple frameworks only and talks to no third party (ADR-0002).

The tips are non-consumable (ADR-0001).

`Speedometer/` and `SpeedometerTests/` are synchronized folders: a file belongs to its target the moment it exists there. `Supporting Files/Info.plist`, `Supporting Files/StoreKit Configuration.storekit` and `SpeedometerTests/Info.plist` are the declared exceptions, so no bundle copies them as resources.

## Build, Test, Format

```bash
xcodebuild test -scheme Speedometer -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
swiftformat . --config .swiftformat
```

The simulator name has to match an installed one; `xcrun simctl list devices available` shows them. Run SwiftFormat before every commit.

`PurchaseManager` buys, restores and reads the tips through `StoreKitCalls`, so the purchase tests replace it with a fake and need neither `StoreKitTest` nor `StoreKit Configuration.storekit`, which the test runner in Xcode Cloud cannot read; they still need the host app for its window scene. Loading the products and the product IDs are checked by hand: a test purchase from Xcode, where the scheme uses the `.storekit` file.

## Releases

A `release/vX.Y.Z` branch leaves `develop`, is merged into `main` with an annotated tag and back into `develop`.

`MARKETING_VERSION` is changed in `project.pbxproj` directly: the target editor in Xcode moves keys from `Info.plist` into the build settings.

`IPHONEOS_DEPLOYMENT_TARGET` is set once, at project level; the targets inherit it and carry no override.
