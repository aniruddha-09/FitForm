import SwiftUI

/// Main tab view — root of the app navigation.
struct ContentView: View {

    @State private var viewModel = WorkoutViewModel()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ExerciseLibraryView(viewModel: viewModel)
                .tabItem {
                    Label("Workout", systemImage: "figure.strengthtraining.traditional")
                }
                .tag(0)

            WorkoutHistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
                .tag(1)

            SettingsView(viewModel: viewModel)
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(2)
        }
        .task {
            let granted = await viewModel.requestCameraAccess()
            if granted {
                viewModel.setupCamera()
            }
        }
    }
}
