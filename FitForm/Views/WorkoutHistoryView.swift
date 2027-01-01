import SwiftUI

/// Displays past workout sessions with stats.
struct WorkoutHistoryView: View {

    @State private var viewModel = HistoryViewModel()
    @State private var showingExport = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading…")
                } else if viewModel.workouts.isEmpty {
                    emptyState
                        .accessibilityIdentifier(AccessibilityID.History.emptyState)
                } else {
                    workoutList
                }
            }
            .navigationTitle("History")
            .toolbar {
                if !viewModel.workouts.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showingExport = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel("Export workout data")
                        .accessibilityIdentifier(AccessibilityID.History.exportButton)
                    }
                }
            }
            .onAppear {
                viewModel.loadWorkouts()
            }
            .sheet(isPresented: $showingExport) {
                if let data = viewModel.exportJSON(),
                   let url = saveToTempFile(data: data) {
                    ShareLink(item: url) {
                        Label("Share Workout Data", systemImage: "square.and.arrow.up")
                    }
                    .presentationDetents([.medium])
                }
            }
        }
    }

    // MARK: - Stats Summary

    private var statsSummary: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                StatCard(
                    title: "Workouts",
                    value: "\(viewModel.totalWorkoutCount)",
                    icon: "figure.strengthtraining.traditional",
                    color: .blue
                )
                StatCard(
                    title: "Total Reps",
                    value: "\(viewModel.totalReps)",
                    icon: "repeat",
                    color: .green
                )
                StatCard(
                    title: "Avg Form",
                    value: String(format: "%.0f%%", viewModel.averageFormScore),
                    icon: "checkmark.seal.fill",
                    color: .orange
                )
                StatCard(
                    title: "Calories",
                    value: String(format: "%.0f", viewModel.totalCalories),
                    icon: "flame.fill",
                    color: .red
                )
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Workout List

    private var workoutList: some View {
        List {
            Section {
                statsSummary
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            Section("This Week") {
                ForEach(viewModel.thisWeekWorkouts) { session in
                    WorkoutHistoryRow(session: session)
                }
                .onDelete { indices in
                    for index in indices {
                        let session = viewModel.thisWeekWorkouts[index]
                        viewModel.deleteWorkout(session)
                    }
                }
            }

            Section("All Workouts") {
                ForEach(viewModel.workouts) { session in
                    WorkoutHistoryRow(session: session)
                }
                .onDelete { indices in
                    for index in indices {
                        let session = viewModel.workouts[index]
                        viewModel.deleteWorkout(session)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Workouts Yet", systemImage: "figure.strengthtraining.traditional")
        } description: {
            Text("Complete your first workout to see your history here.")
        }
    }

    private func saveToTempFile(data: Data) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("FitForm_Export.json")
        do {
            try data.write(to: url)
            return url
        } catch {
            return nil
        }
    }
}

// MARK: - History Row

struct WorkoutHistoryRow: View {

    let session: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(session.title)
                    .font(.headline)
                Spacer()
                Text(session.startTime, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                Label("\(session.totalReps) reps", systemImage: "repeat")
                Label(String(format: "%.0f%%", session.averageFormScore), systemImage: "checkmark.seal")
                Label(session.formattedDuration, systemImage: "clock")
                if session.caloriesEstimate > 0 {
                    Label(String(format: "%.0f kcal", session.caloriesEstimate), systemImage: "flame")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            // Exercise badges
            HStack(spacing: 4) {
                ForEach(session.exerciseTypes, id: \.self) { type in
                    Text(type.displayName)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Stat Card

struct StatCard: View {

    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value)
                .font(.title3.weight(.bold))

            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(width: 80)
        .padding(.vertical, 12)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
