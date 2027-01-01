import SwiftUI

/// Build and save custom workout routines.
struct CustomWorkoutBuilderView: View {

    @State private var customWorkouts: [CustomWorkout] = CustomWorkout.loadAll()
    @State private var showingEditor = false
    @State private var editingWorkout: CustomWorkout?

    var body: some View {
        List {
            if customWorkouts.isEmpty {
                ContentUnavailableView {
                    Label("No Custom Workouts", systemImage: "plus.circle")
                } description: {
                    Text("Create your own workout routine with your favorite exercises.")
                }
            }

            ForEach(customWorkouts) { workout in
                VStack(alignment: .leading, spacing: 6) {
                    Text(workout.name)
                        .font(.headline)

                    HStack(spacing: 4) {
                        ForEach(workout.exercises.prefix(4)) { entry in
                            if let ex = entry.exercise {
                                Text(ex.displayName)
                                    .font(.caption2)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.blue.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                        }
                        if workout.exercises.count > 4 {
                            Text("+\(workout.exercises.count - 4)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text("\(workout.exercises.count) exercises • \(workout.exercises.reduce(0) { $0 + $1.sets }) total sets")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        if let index = customWorkouts.firstIndex(where: { $0.id == workout.id }) {
                            customWorkouts.remove(at: index)
                            CustomWorkout.saveAll(customWorkouts)
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("My Workouts")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    editingWorkout = CustomWorkout(name: "")
                    showingEditor = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingEditor) {
            if let editing = editingWorkout {
                WorkoutEditorSheet(workout: editing) { saved in
                    if let index = customWorkouts.firstIndex(where: { $0.id == saved.id }) {
                        customWorkouts[index] = saved
                    } else {
                        customWorkouts.append(saved)
                    }
                    CustomWorkout.saveAll(customWorkouts)
                    showingEditor = false
                }
            }
        }
    }
}

// MARK: - Editor Sheet

struct WorkoutEditorSheet: View {

    @State var workout: CustomWorkout
    let onSave: (CustomWorkout) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var showingExercisePicker = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Workout Name", text: $workout.name)
                }

                Section("Exercises") {
                    ForEach($workout.exercises) { $entry in
                        if let ex = entry.exercise {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(ex.displayName)
                                    .font(.subheadline.weight(.medium))

                                HStack {
                                    Stepper("Sets: \(entry.sets)", value: $entry.sets, in: 1...10)
                                        .font(.caption)
                                }

                                HStack {
                                    Stepper("Reps: \(entry.targetReps)", value: $entry.targetReps, in: 1...50)
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    .onDelete { indices in
                        workout.exercises.remove(atOffsets: indices)
                    }
                    .onMove { from, to in
                        workout.exercises.move(fromOffsets: from, toOffset: to)
                    }

                    Button {
                        showingExercisePicker = true
                    } label: {
                        Label("Add Exercise", systemImage: "plus.circle.fill")
                    }
                }
            }
            .navigationTitle(workout.name.isEmpty ? "New Workout" : workout.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        guard !workout.name.isEmpty else { return }
                        onSave(workout)
                    }
                    .disabled(workout.name.isEmpty || workout.exercises.isEmpty)
                }
            }
            .sheet(isPresented: $showingExercisePicker) {
                ExercisePickerSheet { exercise in
                    workout.exercises.append(
                        CustomWorkout.CustomExerciseEntry(exerciseType: exercise)
                    )
                }
            }
        }
    }
}

// MARK: - Exercise Picker

struct ExercisePickerSheet: View {

    let onSelect: (ExerciseType) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(ExerciseType.allCases, id: \.self) { exercise in
                Button {
                    onSelect(exercise)
                    dismiss()
                } label: {
                    HStack {
                        Image(systemName: exercise.systemImage)
                            .foregroundStyle(.blue)
                            .frame(width: 30)
                        VStack(alignment: .leading) {
                            Text(exercise.displayName)
                                .font(.subheadline.weight(.medium))
                            Text(exercise.muscleGroups.joined(separator: ", "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .foregroundStyle(.primary)
            }
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
