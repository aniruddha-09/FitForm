import SwiftUI
import Charts

/// Weekly and monthly progress charts using Swift Charts.
struct ProgressChartsView: View {

    @State private var viewModel = HistoryViewModel()
    @State private var selectedTimeRange: TimeRange = .week

    enum TimeRange: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case allTime = "All Time"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Time range picker
                Picker("Time Range", selection: $selectedTimeRange) {
                    ForEach(TimeRange.allCases, id: \.self) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Reps chart
                chartSection(title: "Total Reps", color: .blue) { workout in
                    Double(workout.totalReps)
                }

                // Form score chart
                chartSection(title: "Average Form Score", color: .green) { workout in
                    workout.averageFormScore
                }

                // Calories chart
                chartSection(title: "Calories Burned", color: .orange) { workout in
                    workout.caloriesEstimate
                }

                // Duration chart
                chartSection(title: "Workout Duration (min)", color: .purple) { workout in
                    workout.duration / 60
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Progress")
        .onAppear { viewModel.loadWorkouts() }
    }

    // MARK: - Chart Section

    @ViewBuilder
    private func chartSection(title: String, color: Color, valueFor: @escaping (WorkoutSession) -> Double) -> some View {
        let filtered = filteredWorkouts
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .padding(.horizontal)

            if filtered.isEmpty {
                Text("No data yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 150)
            } else {
                Chart(filtered) { workout in
                    BarMark(
                        x: .value("Date", workout.startTime, unit: .day),
                        y: .value(title, valueFor(workout))
                    )
                    .foregroundStyle(color.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: selectedTimeRange == .week ? .day : .weekOfYear)) { value in
                        AxisGridLine()
                        AxisValueLabel(format: selectedTimeRange == .week ? .dateTime.weekday(.abbreviated) : .dateTime.month(.abbreviated).day())
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .frame(height: 180)
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 8)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal)
    }

    private var filteredWorkouts: [WorkoutSession] {
        let now = Date()
        let calendar = Calendar.current

        switch selectedTimeRange {
        case .week:
            let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
            return viewModel.workouts.filter { $0.startTime >= weekAgo }
        case .month:
            let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) ?? now
            return viewModel.workouts.filter { $0.startTime >= monthAgo }
        case .allTime:
            return viewModel.workouts
        }
    }
}
