import SwiftUI
import SwiftData

@main
struct FitFormApp: App {

    init() {
        CrashReporter.shared.install()
    }

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([WorkoutSession.self, ExerciseSet.self])
        let configuration = ModelConfiguration(
            "FitFormWorkouts",
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
