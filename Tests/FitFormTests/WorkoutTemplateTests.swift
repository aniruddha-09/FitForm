import Testing
@testable import FitForm

@Suite("WorkoutTemplate")
struct WorkoutTemplateTests {

    @Test("Built-in templates exist")
    func builtInTemplatesExist() {
        #expect(WorkoutTemplate.builtIn.count == 5)
    }

    @Test("Each template has exercises")
    func templatesHaveExercises() {
        for template in WorkoutTemplate.builtIn {
            #expect(!template.exercises.isEmpty)
        }
    }

    @Test("All template exercises resolve to valid types")
    func templateExercisesResolve() {
        for template in WorkoutTemplate.builtIn {
            for exercise in template.exercises {
                #expect(exercise.exercise != nil, "Exercise '\(exercise.exerciseType)' in '\(template.name)' should resolve")
            }
        }
    }

    @Test("Difficulty levels")
    func difficultyLevels() {
        let difficulties = Set(WorkoutTemplate.builtIn.map(\.difficulty))
        #expect(difficulties.count >= 2)
    }

    @Test("Difficulty display names")
    func difficultyDisplayNames() {
        #expect(WorkoutTemplate.Difficulty.beginner.displayName == "Beginner")
        #expect(WorkoutTemplate.Difficulty.intermediate.displayName == "Intermediate")
        #expect(WorkoutTemplate.Difficulty.advanced.displayName == "Advanced")
    }

    @Test("Template IDs are unique")
    func uniqueIDs() {
        let ids = WorkoutTemplate.builtIn.map(\.id)
        #expect(Set(ids).count == ids.count)
    }
}
