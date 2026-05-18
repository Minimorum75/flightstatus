# FlightStatus — macOS Menu Bar App

A native Swift/SwiftUI flight tracker that lives in your Mac's menu bar.

## Features

- **Track by flight number** — Enter any IATA flight code (e.g. `AA123`, `DL456`) and see live status, departure/arrival times, gate info, and delay.
- **Track by route** — Monitor all flights between two airports (e.g. `JFK → LAX`).
- **Status at a glance** — Menu bar icon changes to reflect the worst status among your tracked flights (on time / delayed / cancelled).
- **Auto-refresh** — Data refreshes every 60 seconds automatically; manual refresh button also available.
- **Persistent tracking** — Your tracked flights survive app restarts (stored in `UserDefaults`).
- **Expandable rows** — Click any tracked item to expand and see individual flight details.

## Requirements

- macOS 13 Ventura or later
- Xcode 15 or later

## Build & Run

1. Clone the repo.
2. Open `FlightStatus/FlightStatus.xcodeproj` in Xcode.
3. Select the **FlightStatus** scheme and press **⌘R**.
4. The app will appear in your menu bar as ✈ — no Dock icon.

> **Note:** The app currently uses **mock data** so you can explore the UI without an API key. See below to wire up a real flight data API.

## Connecting a Real API

The service layer is behind a protocol (`FlightServiceProtocol` in `FlightService.swift`), making it trivial to swap in a real data source.

### AviationStack (recommended free tier)

1. Sign up at [aviationstack.com](https://aviationstack.com) and get a free API key.
2. In `FlightService.swift`, uncomment `AviationStackService` and implement the response decoders.
3. In `FlightViewModel.swift`, replace `MockFlightService()` with `AviationStackService(apiKey: "YOUR_KEY")`.

Other supported APIs (FlightAware AeroAPI, OpenSky Network) follow the same pattern — implement `FlightServiceProtocol` and swap.

## Project Structure

```
FlightStatus/
├── FlightStatus.xcodeproj/
└── FlightStatus/
    ├── FlightTrackerApp.swift   # @main entry point
    ├── AppDelegate.swift        # NSStatusItem + NSPopover setup
    ├── Models.swift             # Flight, TrackedItem, FlightStatus
    ├── FlightService.swift      # Protocol + MockFlightService + API stub
    ├── FlightViewModel.swift    # @MainActor ObservableObject, persistence
    ├── ContentView.swift        # Popover root view
    ├── FlightRowView.swift      # Individual flight detail row
    ├── AddFlightView.swift      # Sheet for adding a flight/route
    ├── Assets.xcassets/
    ├── Info.plist               # LSUIElement=YES hides Dock icon
    └── FlightStatus.entitlements
```
