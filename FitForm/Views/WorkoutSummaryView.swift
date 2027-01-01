import SwiftUI

/// Post-workout summary with stats, form breakdown, and save options.
struct WorkoutSummaryView: View {

    @Bindable var viewModel: WorkoutViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var isSaving = false
    @State private var showingShareSheet = false
    @State private var newBadges: [Achievement] = []
    @State private var achievementManager = AchievementManager()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection

                    // Key metrics
                    metricsGrid

                    // Sets breakdown
                    if !viewModel.completedSets.isEmpty {
                        setsSection
                    }

                    // Performance metrics
                    performanceSection

                    // New badges
                    if !newBadges.isEmpty {
                        badgesSection
                    }

                    // Action buttons
                    actionButtons
                }
                .padding()
            }
            .navigationTitle("Workout Summary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 48))
                .foregroundStyle(.yellow)

            Text("Great Workout!")
                .font(.title.weight(.bold))

            Text(formatDuration(viewModel.elapsedTime))
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    // MARK: - Metrics Grid

    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MetricTile(
                title: "Total Reps",
                value: "\(viewModel.completedSets.reduce(0) { $0 + $1.completedReps })",
                icon: "repeat",
                color: .blue
            )

            MetricTile(
                title: "Avg Form",
                value: String(format: "%.0f%%", averageFormScore),
                icon: "checkmark.seal.fill",
                color: AppConstants.Colors.formColor(score: averageFormScore)
            )

            MetricTile(
                title: "Calories",
                value: String(format: "%.0f", viewModel.totalCalories),
                icon: "flame.fill",
                color: .orange
            )

            MetricTile(
                title: "Sets",
                value: "\(viewModel.completedSets.count)",
                icon: "list.number",
                color: .purple
            )
        }
    }

    // MARK: - Sets Breakdown

    private var setsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sets Breakdown")
                .font(.headline)

            ForEach(Array(viewModel.completedSets.enumerated()), id: \.offset) { index, set in
                HStack {
                    Text("Set \(index + 1)")
                        .font(.subheadline.weight(.medium))

                    Spacer()

                    if let exerciseType = set.exerciseType {
                        Text(exerciseType.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text("\(set.completedReps) reps")
                        .font(.subheadline)

                    Text(String(format: "%.0f%%", set.formScoreOverall))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppConstants.Colors.formColor(score: set.formScoreOverall))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(.regularMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    // MARK: - Performance

    private var performanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Performance")
                .font(.headline)

            HStack(spacing: 16) {
                PerformanceItem(
                    label: "Avg FPS",
                    value: String(format: "%.0f", viewModel.performanceMetrics.averageFPS)
                )
                PerformanceItem(
                    label: "Avg Inference",
                    value: String(format: "%.0fms", viewModel.performanceMetrics.averageInferenceTimeMs)
                )
                PerformanceItem(
                    label: "Frames",
                    value: "\(viewModel.performanceMetrics.totalFramesProcessed)"
                )
            }
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Badges

    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("New Badges Unlocked!")
                .font(.headline)
                .foregroundStyle(.orange)

            ForEach(newBadges) { badge in
                HStack(spacing: 12) {
                    Image(systemName: badge.icon)
                        .font(.title2)
                        .foregroundStyle(badge.category.color)
                    VStack(alignment: .leading) {
                        Text(badge.title)
                            .font(.subheadline.weight(.semibold))
                        Text(badge.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(badge.category.color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    // MARK: - Actions

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                isSaving = true
                viewModel.saveWorkout()
                achievementManager.recordWorkoutDate()
                let totalReps = viewModel.completedSets.reduce(0) { $0 + $1.completedReps }
                newBadges = achievementManager.checkAchievements(
                    totalWorkouts: 1,
                    totalReps: totalReps,
                    totalCalories: viewModel.totalCalories,
                    bestFormScore: viewModel.completedSets.map(\.formScoreOverall).max() ?? 0,
                    avgFormInWorkout: averageFormScore
                )
                Task {
                    await viewModel.saveToHealthKit()
                    isSaving = false
                }
            } label: {
                HStack {
                    if isSaving {
                        ProgressView()
                            .tint(.white)
                    }
                    Text(isSaving ? "Saving…" : "Save Workout")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(isSaving)
            .accessibilityLabel("Save workout to history")
            .accessibilityIdentifier(AccessibilityID.Summary.saveButton)

            // Share button
            Button {
                showingShareSheet = true
            } label: {
                Label("Share Workout Card", systemImage: "square.and.arrow.up")
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .sheet(isPresented: $showingShareSheet) {
                let exerciseNames = viewModel.completedSets.compactMap { $0.exerciseType?.displayName }
                WorkoutShareSheet(
                    totalReps: viewModel.completedSets.reduce(0) { $0 + $1.completedReps },
                    avgFormScore: averageFormScore,
                    calories: viewModel.totalCalories,
                    duration: viewModel.elapsedTime,
                    exercises: Array(Set(exerciseNames))
                )
            }

            Button {
                dismiss()
            } label: {
                Text("Discard")
                    .font(.subheadline)
                    .foregroundStyle(.red)
            }
            .accessibilityLabel("Discard workout without saving")
            .accessibilityIdentifier(AccessibilityID.Summary.discardButton)
        }
    }

    // MARK: - Helpers

    private var averageFormScore: Double {
        guard !viewModel.completedSets.isEmpty else { return 0 }
        return viewModel.completedSets.reduce(0.0) { $0 + $1.formScoreOverall } / Double(viewModel.completedSets.count)
    }

    private func formatDuration(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return "\(minutes)m \(seconds)s"
    }
}

// MARK: - Metric Tile

struct MetricTile: View {

    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title2.weight(.bold))

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Performance Item

struct PerformanceItem: View {

    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.weight(.semibold))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
