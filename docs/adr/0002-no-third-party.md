# The app talks to no third party

The app uses Apple frameworks only and sends nothing to anyone but Apple: tips run on StoreKit 2, which replaced RevenueCat, and location stays on the device. This keeps the privacy manifest free of collected data and needs no account or server. A dependency or service that sends data off the device, analytics and crash reporting included, reopens this decision.
