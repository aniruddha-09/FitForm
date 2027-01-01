import SwiftUI

/// Browse all available exercises and start a workout.
struct ExerciseLibraryView: View {

    @Bindable var viewModel: WorkoutViewModel
    @State private var searchText = ""
    @State private var selectedMuscleGroup: String?
    @State private var showingWorkout = false

    private var filteredExercises: [ExerciseType] {
        var exercises = ExerciseType.allCases

        if !searchText.isEmpty {
            exercises = exercises.filter {
                $0.displayName.localizedCaseInsensitiveContains(searchText)
            }
        }

        if let muscle = selectedMuscleGroup {
            exercises = exercises.filter { $0.muscleGroups.contains(muscle) }
        }

        return exercises
    }

    private var allMuscleGroups: [String] {
        Array(Set(ExerciseType.allCases.flatMap(\.muscleGroups))).sorted()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Muscle group filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(title: "All", isSelected: selectedMuscleGroup == nil) {
                                selectedMuscleGroup = nil
                            }
                            .accessibilityIdentifier(AccessibilityID.ExerciseLibrary.filterAll)
                            ForEach(allMuscleGroups, id: \.self) { muscle in
                                FilterChip(title: muscle, isSelected: selectedMuscleGroup == muscle) {
                                    selectedMuscleGroup = (selectedMuscleGroup == muscle) ? nil : muscle
                                }
                                .accessibilityIdentifier(AccessibilityID.ExerciseLibrary.filterChip(muscle))
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Exercise cards
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(filteredExercises, id: \.self) { exercise in
                            NavigationLink {
                                ExerciseDetailView(exercise: exercise) {
                                    viewModel.startWorkout(exercise: exercise)
                                    showingWorkout = true
                                }
                            } label: {
                                ExerciseCard(exercise: exercise) {
                                    viewModel.startWorkout(exercise: exercise)
                                    showingWorkout = true
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier(AccessibilityID.ExerciseLibrary.exerciseCard(exercise.rawValue))
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Exercises")
            .searchable(text: $searchText, prompt: "Search exercises")
        .accessibilityIdentifier(AccessibilityID.ExerciseLibrary.searchField)
            .fullScreenCover(isPresented: $showingWorkout) {
                NavigationStack {
                    WorkoutView(viewModel: viewModel)
                }
            }
        }
    }
}

// MARK: - Exercise Card

struct ExerciseCard: View {

    let exercise: ExerciseType
    let onStart: () -> Void

    var body: some View {
        Button(action: onStart) {
            VStack(spacing: 8) {
                Image(systemName: exercise.systemImage)
                    .font(.system(size: 32))
                    .foregroundStyle(.blue)
                    .frame(height: 44)

                Text(exercise.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(exercise.muscleGroups.joined(separator: ", "))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Image(systemName: exercise.isRepBased ? "repeat" : "timer")
                        .font(.caption2)
                    Text(exercise.isRepBased ? "\(exercise.defaultTargetReps) reps" : "\(exercise.defaultHoldDuration)s")
                        .font(.caption2)
                }
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(exercise.displayName). \(exercise.muscleGroups.joined(separator: ", "))")
    }
}

// MARK: - Filter Chip

struct FilterChip: View {

    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.secondary.opacity(0.15))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
