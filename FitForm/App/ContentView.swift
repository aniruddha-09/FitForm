import SwiftUI

/// Main tab view — root of the app navigation.
struct ContentView: View {

    @State private var viewModel = WorkoutViewModel()
    @State private var selectedTab = 0
    @State private var isOnboardingComplete = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")

    var body: some View {
        if isOnboardingComplete {
            mainContent
        } else {
            OnboardingView(isOnboardingComplete: $isOnboardingComplete)
        }
    }

    private var mainContent: some View {
        TabView(selection: $selectedTab) {
            ExerciseLibraryView(viewModel: viewModel)
                .tabItem {
                    Label("Workout", systemImage: "figure.strengthtraining.traditional")
                }
                .tag(0)
                .accessibilityIdentifier(AccessibilityID.Tabs.workout)

            NavigationStack {
                WorkoutTemplatesView(viewModel: viewModel)
            }
            .tabItem {
                Label("Templates", systemImage: "list.bullet.rectangle")
            }
            .tag(1)

            NavigationStack {
                ProgressChartsView()
            }
            .tabItem {
                Label("Progress", systemImage: "chart.bar.fill")
            }
            .tag(2)

            WorkoutHistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
                .tag(3)
                .accessibilityIdentifier(AccessibilityID.Tabs.history)

            SettingsView(viewModel: viewModel)
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(4)
                .accessibilityIdentifier(AccessibilityID.Tabs.settings)
        }
        .task {
            let granted = await viewModel.requestCameraAccess()
            if granted {
                viewModel.setupCamera()
            }
        }
    }
}
