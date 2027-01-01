import SwiftUI

/// App settings with all workout preferences.
struct SettingsView: View {

    @Bindable var viewModel: WorkoutViewModel
    @State private var localSettings: WorkoutSettings

    init(viewModel: WorkoutViewModel) {
        self.viewModel = viewModel
        _localSettings = State(initialValue: viewModel.settings)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Workout") {
                    Stepper(
                        "Countdown: \(localSettings.countdownSeconds)s",
                        value: $localSettings.countdownSeconds,
                        in: 1...10
                    )

                    Stepper(
                        "Rest between sets: \(localSettings.restBetweenSets)s",
                        value: $localSettings.restBetweenSets,
                        in: 5...120,
                        step: 5
                    )
                }

                Section("Feedback") {
                    Toggle("Audio Feedback", isOn: $localSettings.audioFeedbackEnabled)
                    Toggle("Haptic Feedback", isOn: $localSettings.hapticFeedbackEnabled)
                    Toggle("Voice Coach", isOn: $localSettings.voiceCoachEnabled)
                }

                Section("Display") {
                    Toggle("Skeleton Overlay", isOn: $localSettings.showSkeletonOverlay)
                    Toggle("Form Feedback", isOn: $localSettings.showFormFeedback)
                    Toggle("Rep Counter", isOn: $localSettings.showRepCounter)
                    Toggle("Calorie Estimate", isOn: $localSettings.showCalorieEstimate)
                }

                Section("Detection") {
                    Toggle("Auto-Detect Exercise", isOn: $localSettings.autoDetectExercise)

                    VStack(alignment: .leading) {
                        Text("Confidence Threshold: \(localSettings.poseConfidenceThreshold, specifier: "%.1f")")
                        Slider(value: $localSettings.poseConfidenceThreshold, in: 0.1...0.9, step: 0.1)
                    }

                    Stepper(
                        "Frame Skip: \(localSettings.frameSkipInterval)",
                        value: $localSettings.frameSkipInterval,
                        in: 1...5
                    )

                    Picker("Form Strictness", selection: $localSettings.formStrictnessLevel) {
                        ForEach(WorkoutSettings.FormStrictness.allCases, id: \.self) { level in
                            Text(level.rawValue.capitalized).tag(level)
                        }
                    }
                }

                Section("Health") {
                    Toggle("Save to HealthKit", isOn: $localSettings.saveToHealthKit)
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .onChange(of: localSettings) { _, newValue in
                viewModel.updateSettings(newValue)
            }
        }
    }
}
