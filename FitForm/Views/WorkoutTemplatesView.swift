import SwiftUI

/// Displays predefined workout templates grouped by difficulty.
struct WorkoutTemplatesView: View {

    @Bindable var viewModel: WorkoutViewModel
    @State private var showingWorkout = false
    @State private var selectedDifficulty: WorkoutTemplate.Difficulty?

    private var filteredTemplates: [WorkoutTemplate] {
        guard let difficulty = selectedDifficulty else {
            return WorkoutTemplate.builtIn
        }
        return WorkoutTemplate.builtIn.filter { $0.difficulty == difficulty }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Difficulty filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isSelected: selectedDifficulty == nil) {
                            selectedDifficulty = nil
                        }
                        ForEach(WorkoutTemplate.Difficulty.allCases, id: \.self) { difficulty in
                            FilterChip(title: difficulty.displayName, isSelected: selectedDifficulty == difficulty) {
                                selectedDifficulty = (selectedDifficulty == difficulty) ? nil : difficulty
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // Template cards
                ForEach(filteredTemplates) { template in
                    TemplateCard(template: template) {
                        if let first = template.exercises.first?.exercise {
                            viewModel.startWorkout(exercise: first)
                            showingWorkout = true
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Templates")
        .fullScreenCover(isPresented: $showingWorkout) {
            NavigationStack {
                WorkoutView(viewModel: viewModel)
            }
        }
    }
}

// MARK: - Template Card

struct TemplateCard: View {

    let template: WorkoutTemplate
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(template.name)
                    .font(.headline)
                Spacer()
                Text(template.difficulty.displayName)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(difficultyColor.opacity(0.15))
                    .foregroundStyle(difficultyColor)
                    .clipShape(Capsule())
            }

            Text(template.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            // Exercise list
            HStack(spacing: 4) {
                ForEach(template.exercises.prefix(4), id: \.exerciseType) { item in
                    if let exercise = item.exercise {
                        HStack(spacing: 2) {
                            Image(systemName: exercise.systemImage)
                                .font(.caption2)
                            Text("\(item.sets)x\(item.targetReps)")
                                .font(.caption2)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.blue.opacity(0.08))
                        .clipShape(Capsule())
                    }
                }
            }

            Button(action: onStart) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Start Workout")
                }
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var difficultyColor: Color {
        switch template.difficulty {
        case .beginner: .green
        case .intermediate: .orange
        case .advanced: .red
        }
    }
}
