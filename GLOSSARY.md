# Speedometer

The language of an app that shows how fast the iPhone moves and where it is. Each term names its German form, which the app shows as the translation of its English source text.

## Language

**Gauge**:
The quarter arc around the speed that fills with it, full at 240 km/h, for the split at 7 m/s, with a tick at every sixth. It glides toward each new reading together with the speed. The word is never shown in the app. In code it is `CircularView`.
_Avoid_: dial, ring

**Location** (Standort):
Where the phone is, shown as latitude and longitude in degrees, minutes and seconds.
_Avoid_: position, coordinates

**No signal** (Kein GPS-Signal):
The state in which the phone has no usable location: the speed reads “–”, the gauge is empty, and “No GPS signal” stands where the location does.
_Avoid_: GPS lost, offline

**Precise Location off** (Genauer Standort ist aus):
The state in which the user allowed only an approximate location: the speed reads “–”, the gauge is empty, and “Precise Location is off” stands where the location does.
_Avoid_: approximate location, reduced accuracy

**Speed** (Geschwindigkeit):
How fast the phone moves, in the selected unit, as a whole number or, for the split, as minutes and seconds; at or below 0.5 m/s it reads 0, at No signal and Precise Location off “–”. Between readings it counts toward the latest one together with the gauge, unless Reduce Motion is on. An invalid, inaccurate or stale reading leaves the last speed on screen.
_Avoid_: velocity, Tempo

**Split** (min./500m):
The unit that gives the time for 500 meters as minutes and seconds, as rowers read it.
_Avoid_: pace

**Supporter**:
A user who has bought at least one tip that was not refunded. The word is never shown in the app.
_Avoid_: premium, Pro

**Theme** (Farbmotiv):
One of the color sets of the app, each with its own app icon: Pear for everyone, Blueberry, Orange and Raspberry for supporters.
_Avoid_: color scheme, skin

**Tip** (Trinkgeld):
A one-time purchase of an amount the user chooses, which makes the user a supporter. The app shows the German word nowhere yet.
_Avoid_: donation, in-app purchase, unlock

**Tip jar** (Sparschwein):
The part of the settings that offers the three tips to a user who is not yet a supporter. In code it is `InAppStoreViewController`.
_Avoid_: store, shop

**Trip distance** (Tagesstrecke):
How far the phone has moved since the user last reset it, shown below the location as “Trip distance 12.3 km” in the length unit of the selected unit: kilometers for km/h, m/s and the split, miles for mph, nautical miles for knots. It counts only while the phone moves with an accurate location, also in the background and with the screen locked, where 150 seconds at a standstill, with No signal or with Precise Location off end it, and survives launches.
_Avoid_: odometer, trip, mileage

**Unit** (Einheit):
The selected speed unit: km/h, mph, m/s, knots or the split. A swipe down selects the next one.
_Avoid_: speed type
