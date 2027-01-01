import SwiftUI

/// The active workout screen with camera feed, skeleton overlay, and real-time stats.
struct WorkoutView: View {

    @Bindable var viewModel: WorkoutViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            // Camera feed background
            Color.black.ignoresSafeArea()

            GeometryReader { geometry in
                ZStack {
                    // Skeleton overlay
                    if viewModel.settings.showSkeletonOverlay {
                        PoseOverlayView(
                            pose: viewModel.currentPose,
                            viewSize: geometry.size
                        )
                    }

                    // UI Overlay
                    VStack {
                        topBar(geometry: geometry)
                        Spacer()

                        // Form feedback
                        if viewModel.settings.showFormFeedback {
                            formFeedbackBar
                        }

                        bottomControls
                    }
                    .padding()

                    // Countdown overlay
                    if viewModel.workoutState == .countdown {
                        countdownOverlay
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .onDisappear {
            viewModel.cleanup()
        }
        .alert(item: Binding(
            get: { viewModel.alertContext },
            set: { viewModel.alertContext = $0 }
        )) { context in
            Alert(
                title: Text(context.title),
                message: Text(context.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    // MARK: - Top Bar

    @ViewBuilder
    private func topBar(geometry: GeometryProxy) -> some View {
        HStack {
            // Timer
            VStack(alignment: .leading, spacing: 2) {
                Text(formatTime(viewModel.elapsedTime))
                    .font(.system(.title2, design: .monospaced, weight: .bold))
                    .foregroundStyle(.white)

                if viewModel.settings.showCalorieEstimate {
                    Label(
                        String(format: "%.0f kcal", viewModel.totalCalories),
                        systemImage: "flame.fill"
                    )
                    .font(.caption)
                    .foregroundStyle(.orange)
                }
            }

            Spacer()

            // Rep counter
            if viewModel.settings.showRepCounter && viewModel.currentExercise.isRepBased {
                VStack(spacing: 2) {
                    Text("\(viewModel.repCount)")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text("REPS")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.7))
                        .accessibilityIdentifier(AccessibilityID.Workout.repCounter)
                }
            }

            Spacer()

            // Form score
            if let score = viewModel.latestFormScore {
                VStack(spacing: 2) {
                    Text(score.grade)
                        .font(.system(size: 32, weight: .black))
                        .foregroundStyle(AppConstants.Colors.formColor(score: score.overall))

                    Text("FORM")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.7))
                        .accessibilityIdentifier(AccessibilityID.Workout.formGrade)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Form Feedback Bar

    private var formFeedbackBar: some View {
        VStack(spacing: 4) {
            ForEach(viewModel.currentFormFeedback.prefix(2), id: \.message) { feedback in
                HStack(spacing: 6) {
                    Image(systemName: feedback.systemImage)
                        .font(.caption)
                    Text(feedback.message)
                        .font(.caption.weight(.medium))
                }
                .foregroundStyle(feedback.color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(feedback.color.opacity(0.15))
                .clipShape(Capsule())
            }
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.currentFormFeedback.map(\.message))
    }

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        HStack(spacing: 24) {
            // Exercise name
            VStack(alignment: .leading, spacing: 2) {
                Image(systemName: viewModel.currentExercise.systemImage)
                    .font(.title3)
                Text(viewModel.currentExercise.displayName)
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(.white)

            Spacer()

            // Pause/Resume
            if viewModel.workoutState == .active {
                Button {
                    viewModel.pauseWorkout()
                } label: {
                    Image(systemName: "pause.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.white)
                }
                .accessibilityLabel("Pause workout")
                .accessibilityIdentifier(AccessibilityID.Workout.pauseButton)
            } else if viewModel.workoutState == .paused {
                Button {
                    viewModel.resumeWorkout()
                } label: {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.green)
                }
                .accessibilityLabel("Resume workout")
                .accessibilityIdentifier(AccessibilityID.Workout.resumeButton)
            }

            // Finish
            Button {
                viewModel.finishWorkout()
            } label: {
                Image(systemName: "stop.circle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.red)
            }
            .accessibilityLabel("Finish workout")
            .accessibilityIdentifier(AccessibilityID.Workout.finishButton)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Countdown Overlay

    private var countdownOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Text("\(viewModel.countdownValue)")
                    .font(.system(size: 120, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .scaleEffect(viewModel.countdownValue > 0 ? 1.0 : 0.5)
                    .animation(.spring(response: 0.3), value: viewModel.countdownValue)

                Text("Get Ready!")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.8))
                    .accessibilityIdentifier(AccessibilityID.Workout.countdownLabel)
            }
        }
    }

    // MARK: - Helpers

    private func formatTime(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
