import SwiftUI

@main
struct FlightTrackerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No windows — app lives entirely in the menu bar.
        // Settings scene satisfies the requirement for at least one Scene.
        Settings {
            EmptyView()
        }
    }
}
