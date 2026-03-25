# DropApin

![Swift](https://img.shields.io/badge/Swift-5.0-orange?logo=swift)
![iOS](https://img.shields.io/badge/iOS-17%2B-blue?logo=apple)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blue)
![MapKit](https://img.shields.io/badge/Maps-MapKit-green)
![License](https://img.shields.io/badge/license-MIT-lightgrey)

**Drop a pin. Walk away. Find your way back.**

DropApin is a minimal iOS app that solves one specific problem: you need to remember exactly where you are right now so you can return to it later. Drop a pin at your parked car, your campsite, the mall entrance, or anywhere else — then get back to it with a route drawn directly on the map.

---

## What it does

1. **Drop a pin** at your current GPS location with one tap
2. **Navigate back** — a walking, driving, or transit route is drawn on the map inside the app (no switching to Apple Maps)
3. **Share** the pin location via Messages, AirDrop, or any other app
4. **Pin persists** — close the app, lock your phone, come back later. Your pin is still there.

---

## Screenshots

> _Add your own screenshots here by dragging images into this section on GitHub._

| Map with pin | Route displayed | Share sheet |
|---|---|---|
| _(screenshot)_ | _(screenshot)_ | _(screenshot)_ |

---

## Features

- Full-screen real map (Apple Maps tiles via MapKit)
- One-tap pin drop at current GPS location
- In-app route display — walking, driving, or transit — with distance and ETA
- Pin survives app restarts (stored in UserDefaults)
- Move pin by dropping again (only one pin at a time, by design)
- Share pin as an Apple Maps link via the iOS share sheet
- Works with iMessage — the recipient gets a tappable map preview
- Clean frosted-glass button panel; large tap targets
- No account required, no ads, no tracking

---

## Requirements

| Requirement | Minimum |
|---|---|
| iOS | 17.0 |
| Xcode | 15.0 (Xcode 16+ recommended) |
| Device | iPhone with GPS |
| Internet | Required for map tiles and route calculation |

The app runs on iPad too but is optimized for iPhone.

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/DropApin.git
cd DropApin
```

### 2. Open in Xcode

Double-click `DropApin.xcodeproj`, or:

```bash
open DropApin.xcodeproj
```

### 3. Set your signing team

1. Click **DropApin** at the top of the file navigator (blue icon)
2. Select the **DropApin** target
3. Go to the **Signing & Capabilities** tab
4. Under **Team**, select your Apple ID (a free Apple ID works for personal use)

### 4. Run on your iPhone

- Connect your iPhone via USB
- Select your device from the dropdown at the top of Xcode
- Press **▶ Run**
- Grant location permission when prompted on first launch

> **Note:** With a free Apple ID, the app expires after 7 days. Reconnect your phone and press Run to renew it. A paid Apple Developer account ($99/year) removes this limitation.

---

## How to Use

1. **Launch the app** — the map opens centered on your location (blue dot)
2. **Tap "Drop Pin Here"** — a red pin appears at your exact location and is saved
3. Walk away, go shopping, explore — come back whenever
4. **Tap "Navigate Back"** — choose Walking, Driving, or Transit
5. A blue route line appears on the map with your distance and estimated time
6. **Follow the route** back to your pin
7. **Tap "Remove"** when you're done to clear the pin for next time

### Sharing a pin

Tap **Share** → choose **Messages** → select a contact. They receive a text message with a link that opens the location in Apple Maps.

---

## Architecture

The app is intentionally minimal — four Swift files, no third-party dependencies.

| File | Role |
|---|---|
| `DropApinApp.swift` | App entry point (`@main`) |
| `ContentView.swift` | All UI: map, buttons, route display, share sheet |
| `LocationManager.swift` | CoreLocation wrapper — requests permission, publishes GPS updates |
| `PinStorage.swift` | Persists the single pin coordinate to UserDefaults |

```
ContentView
├── LocationManager  (GPS)
└── PinStorage       (persistence)
```

---

## Technical Details

| Component | Technology |
|---|---|
| UI framework | SwiftUI |
| Map rendering | MapKit (iOS 17 `Map` API) |
| Route calculation | `MKDirections` |
| Route display | `MapPolyline` |
| GPS | CoreLocation / `CLLocationManager` |
| Persistence | `UserDefaults` (two `Double` values) |
| Share sheet | `UIActivityViewController` (UIKit bridge) |

### Why UserDefaults instead of CoreData?

The saved state is exactly two `Double` values (latitude and longitude). UserDefaults is the right tool for simple key-value data. CoreData or SwiftData would add significant boilerplate with no benefit here.

### Why no voice navigation?

Turn-by-turn voice guidance requires either integrating a third-party navigation SDK or implementing a full routing engine. For the intended use case — walk back to where you parked — a visual route on the map is sufficient and keeps the app simple.

---

## Limitations

- **No voice navigation** — visual route only
- **Single pin** — by design; one spot at a time avoids confusion
- **Requires GPS and internet** — map tiles and route data need a connection
- **7-day certificate expiry** — with a free Apple ID, the app must be rebuilt weekly via Xcode. A paid Apple Developer account removes this.

---

## License

MIT License. See [LICENSE](LICENSE) for details.

---

## Contributing

This is a personal project, but suggestions and bug reports are welcome via [Issues](../../issues).
