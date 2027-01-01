import SwiftUI
import HealthKit

/// Watch companion showing live workout stats and heart rate.
struct WatchWorkoutView: View {

    @State private var isWorkoutActive = false
    @State private var repCount = 0
    @State private var heartRate: Double = 0
    @State private var elapsedTime: TimeInterval = 0
    @State private var calories: Double = 0
    @State private var timer: Timer?

    private let healthStore = HKHealthStore()

    var body: some View {
        NavigationStack {
            if isWorkoutActive {
                activeView
            } else {
                startView
            }
        }
    }

    // MARK: - Start Screen

    private var startView: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 36))
                .foregroundStyle(.green)

            Text("FitForm")
                .font(.headline)

            Button {
                startWorkout()
            } label: {
                Text("Start Workout")
                    .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
        }
    }

    // MARK: - Active Workout

    private var activeView: some View {
        ScrollView {
            VStack(spacing: 14) {
                // Heart rate
                HStack {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.red)
                    Text("\(Int(heartRate))")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                    Text("BPM")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Divider()

                // Stats
                HStack {
                    VStack {
                        Text("\(repCount)")
                            .font(.title3.weight(.bold))
                        Text("Reps")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)

                    VStack {
                        Text(formatTime(elapsedTime))
                            .font(.title3.weight(.bold))
                        Text("Time")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }

                HStack {
                    VStack {
                        Text(String(format: "%.0f", calories))
                            .font(.title3.weight(.bold))
                        Text("Cal")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }

                Divider()

                Button(role: .destructive) {
                    stopWorkout()
                } label: {
                    Text("End Workout")
                        .font(.caption.weight(.semibold))
                }
            }
        }
        .navigationTitle("Workout")
    }

    // MARK: - Workout Control

    private func startWorkout() {
        isWorkoutActive = true
        elapsedTime = 0
        repCount = 0
        calories = 0
        heartRate = 72

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime += 1
            // Simulated heart rate fluctuation
            heartRate = 72 + Double.random(in: -5...30)
            calories += 0.15
        }
    }

    private func stopWorkout() {
        timer?.invalidate()
        timer = nil
        isWorkoutActive = false
    }

    private func formatTime(_ interval: TimeInterval) -> String {
        let m = Int(interval) / 60
        let s = Int(interval) % 60
        return String(format: "%d:%02d", m, s)
    }
}
