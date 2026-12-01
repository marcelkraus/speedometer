# App Store screenshots

The screenshots of the App Store listing, in German and English, for the iPhone at 1206 × 2622, the 6.3-inch display App Store Connect asks for. One command per language takes them and lays them out in `var/screenshots/iPhone/DE` or `…/iPhone/EN`, which Git ignores:

```sh
tools/screenshots/take-app-store-screenshots.sh de
tools/screenshots/take-app-store-screenshots.sh en
```

Work files stay in `.scratch/screenshots`. A run takes some two minutes.

## Needs

- An iPhone 17 Pro simulator, or another named in `SIM`
- Google Chrome to set the captions
- Xcode

## The set

`compose.py` holds the order and the captions, two lines each, white on a gradient between the light and the dark variant of the Pear theme's color:

1. 180 km/h on the Nordschleife, one lap behind
2. 88 mph on the south parking lot of the Puente Hills Mall, the Twin Pines Mall of *Back to the Future*
3. 1:40 min./500m on Henley's regatta course, its length behind
4. 42 knots on the Kiel Fjord, in dark mode

The status bar reads 9:41.

## How a run works

1. A debug build takes the speed in meters per second, the location as one `latitude,longitude` and the trip distance from launch arguments and shows them in place of the live readout (`Readout+Screenshot.swift`).
2. The app start counter stays at 1, since a fifth start would ask for a review.
3. The simulator's region stays `en_US`, since the status bar would read “09:41” in a German one; the app gets its own as a launch argument.
4. On exit, also when stopped, the run leaves the simulator without dark mode, status bar override and the language and region it set, since it also runs the tests.
