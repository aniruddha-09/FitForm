import SwiftUI

/// WatchKit companion app entry point.
@main
struct FitFormWatchApp: App {

    var body: some Scene {
        WindowGroup {
            WatchWorkoutView()
        }
    }
}
