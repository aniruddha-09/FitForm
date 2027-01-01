import SwiftUI

/// App settings with all workout preferences.
struct SettingsView: View {

    @Bindable var viewModel: WorkoutViewModel
    @State private var localSettings: WorkoutSettings
    @Environment(ThemeManager.self) private var themeManager

    init(viewModel: WorkoutViewModel) {
        self.viewModel = viewModel
        _localSettings = State(initialValue: viewModel.settings)
    }

    var body: some View {
        @Bindable var theme = themeManager
        NavigationStack {
            Form {
                Section("Workout") {
                    Stepper(
                        "Countdown: \(localSettings.countdownSeconds)s",
                        value: $localSettings.countdownSeconds,
                        in: 1...10
                    )
                    .accessibilityIdentifier(AccessibilityID.Settings.countdownStepper)

                    Stepper(
                        "Rest between sets: \(localSettings.restBetweenSets)s",
                        value: $localSettings.restBetweenSets,
                        in: 5...120,
                        step: 5
                    )
                    .accessibilityIdentifier(AccessibilityID.Settings.restStepper)
                }

                Section("Feedback") {
                    Toggle("Audio Feedback", isOn: $localSettings.audioFeedbackEnabled)
                        .accessibilityIdentifier(AccessibilityID.Settings.audioToggle)
                    Toggle("Haptic Feedback", isOn: $localSettings.hapticFeedbackEnabled)
                        .accessibilityIdentifier(AccessibilityID.Settings.hapticToggle)
                    Toggle("Voice Coach", isOn: $localSettings.voiceCoachEnabled)
                        .accessibilityIdentifier(AccessibilityID.Settings.voiceToggle)
                }

                Section("Display") {
                    Toggle("Skeleton Overlay", isOn: $localSettings.showSkeletonOverlay)
                        .accessibilityIdentifier(AccessibilityID.Settings.skeletonToggle)
                    Toggle("Form Feedback", isOn: $localSettings.showFormFeedback)
                        .accessibilityIdentifier(AccessibilityID.Settings.formFeedbackToggle)
                    Toggle("Rep Counter", isOn: $localSettings.showRepCounter)
                        .accessibilityIdentifier(AccessibilityID.Settings.repCounterToggle)
                    Toggle("Calorie Estimate", isOn: $localSettings.showCalorieEstimate)
                        .accessibilityIdentifier(AccessibilityID.Settings.calorieToggle)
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
                    .accessibilityIdentifier(AccessibilityID.Settings.strictnessPicker)
                }

                Section("Health") {
                    Toggle("Save to HealthKit", isOn: $localSettings.saveToHealthKit)
                        .accessibilityIdentifier(AccessibilityID.Settings.healthKitToggle)
                }

                Section("Appearance") {
                    Picker("Theme", selection: $theme.colorSchemePreference) {
                        ForEach(ThemeManager.ColorSchemePreference.allCases, id: \.self) { pref in
                            Text(pref.rawValue).tag(pref)
                        }
                    }

                    Picker("Accent Color", selection: $theme.accentColorChoice) {
                        ForEach(ThemeManager.AccentColorChoice.allCases, id: \.self) { color in
                            HStack {
                                Circle().fill(color.color).frame(width: 14, height: 14)
                                Text(color.rawValue)
                            }
                            .tag(color)
                        }
                    }
                }

                Section("More") {
                    NavigationLink {
                        AchievementsView()
                    } label: {
                        Label("Achievements", systemImage: "trophy.fill")
                    }

                    NavigationLink {
                        CustomWorkoutBuilderView()
                    } label: {
                        Label("My Custom Workouts", systemImage: "hammer.fill")
                    }

                    NavigationLink {
                        ProgressChartsView()
                    } label: {
                        Label("Progress Charts", systemImage: "chart.bar.fill")
                    }
                }

                Section("Sync") {
                    NavigationLink {
                        CloudSyncSettingsView()
                    } label: {
                        Label("iCloud Sync", systemImage: "icloud.fill")
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.1.0")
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
