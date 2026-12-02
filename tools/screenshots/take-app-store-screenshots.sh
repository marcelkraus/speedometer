#!/bin/zsh
# take-app-store-screenshots.sh de|en—takes the App Store screenshots of one language and lays them out in var/screenshots/iPhone/DE or …/EN
# Needs Xcode and Google Chrome, which sets the captions.
# zsh skips the EXIT trap when errexit ends the script from inside a function, so a failure exits through ZERR instead.
set -u
trap 'exit 1' ZERR

LANGUAGE=${1:-}
[[ $LANGUAGE == de || $LANGUAGE == en ]] || { echo "usage: ${0:t} de|en" >&2; exit 2; }
TOOLS=${0:a:h}; REPOSITORY=${TOOLS:h:h}; WORK=$REPOSITORY/.scratch/screenshots
APP=de.marcelkraus.speedometer
SIMULATOR="iPhone 17 Pro"; REGION=$([[ $LANGUAGE == de ]] && echo de_DE || echo en_US)
export SIM=${SIM:-$(xcrun simctl list devices available | sed -n "s/.*$SIMULATOR (\\([0-9A-F-]*\\)).*/\\1/p" | head -1)}
[[ -n $SIM ]] || { echo "no $SIMULATOR simulator; name one in SIM" >&2; exit 1; }

cd $REPOSITORY
# The simulator also runs the tests, so it leaves without dark mode, status bar override and the language and region of the run.
restore() {
  xcrun simctl terminate $SIM $APP 2>/dev/null || true
  xcrun simctl ui $SIM appearance light 2>/dev/null || true
  xcrun simctl status_bar $SIM clear 2>/dev/null || true
  for key in AppleLanguages AppleLocale; do xcrun simctl spawn $SIM defaults delete -g $key 2>/dev/null || true; done
}
trap restore EXIT
trap 'exit 130' INT TERM

# The 9:41 clock follows the system region, so the region stays en_US and the app gets its own as launch arguments.
reset_simulator() {
  xcrun simctl terminate $SIM $APP 2>/dev/null || true; xcrun simctl uninstall $SIM $APP 2>/dev/null || true
  xcrun simctl shutdown $SIM 2>/dev/null || true
  xcrun simctl boot $SIM; xcrun simctl bootstatus $SIM -b >/dev/null
  xcrun simctl spawn $SIM defaults write -g AppleLanguages -array $LANGUAGE; xcrun simctl spawn $SIM defaults write -g AppleLocale en_US
  xcrun simctl status_bar $SIM override --time "9:41" --dataNetwork wifi --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
}
# take <file> <unit> <meters per second> <latitude,longitude> <trip meters>: launches a debug build on fixed values in place of the live ones and takes it once the gauge has settled.
take() {
  # A fifth start would ask for a review.
  xcrun simctl launch --terminate-running-process $SIM $APP -AppleLanguages "($LANGUAGE)" -AppleLocale $REGION -app_start_counter 1 \
    -unit $2 -screenshotSpeed $3 -screenshotLocation $4 -trip_distance $5 >/dev/null
  sleep 8
  xcrun simctl io $SIM screenshot $1 >/dev/null 2>&1
}

RAW=$WORK/raw/$LANGUAGE
mkdir -p $RAW
xcodebuild -project Speedometer.xcodeproj -scheme Speedometer -configuration Debug -destination "platform=iOS Simulator,id=$SIM" -derivedDataPath $WORK/build build > $WORK/build.log 2>&1 \
  || { echo "build failed, see $WORK/build.log" >&2; exit 1; }
reset_simulator
xcrun simctl install $SIM $WORK/build/Build/Products/Debug-iphonesimulator/Speedometer.app
xcrun simctl privacy $SIM grant location $APP

# The Nordschleife, one lap behind; 88 mph on the south parking lot of the Puente Hills Mall, the Twin Pines Mall; Henley's regatta course, its length behind; 42 knots on the Kiel Fjord.
take $RAW/1-speed.png km/h 50 50.3550,6.9500 20800
take $RAW/2-units.png mph 39.3394 33.9925,-117.9275 1947
take $RAW/3-rowing.png min./500m 5 51.5490,-0.8980 2112
xcrun simctl ui $SIM appearance dark
take $RAW/4-dark.png kn 21.6067 54.3790,10.1950 7778

echo "done: $(python3 -I $TOOLS/compose.py $WORK $LANGUAGE $REPOSITORY/var/screenshots)"
