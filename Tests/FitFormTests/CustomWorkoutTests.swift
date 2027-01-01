import Testing
@testable import FitForm

@Suite("Custom Workout Builder")
struct CustomWorkoutTests {

    @Test("Create custom workout with exercises")
    func createWorkout() {
        var workout = CustomWorkout(name: "Test Routine")
        workout.exercises.append(CustomWorkout.CustomExerciseEntry(exerciseType: .squat, targetReps: 15, sets: 4))
        workout.exercises.append(CustomWorkout.CustomExerciseEntry(exerciseType: .pushup, targetReps: 10, sets: 3))
        #expect(workout.name == "Test Routine")
        #expect(workout.exercises.count == 2)
    }

    @Test("Exercise entry resolves to ExerciseType")
    func exerciseResolution() {
        let entry = CustomWorkout.CustomExerciseEntry(exerciseType: .bicepCurl)
        #expect(entry.exercise == .bicepCurl)
    }

    @Test("Custom workout is codable")
    func codableRoundTrip() throws {
        let workout = CustomWorkout(name: "Test")
        let data = try JSONEncoder().encode(workout)
        let decoded = try JSONDecoder().decode(CustomWorkout.self, from: data)
        #expect(decoded.name == "Test")
        #expect(decoded.id == workout.id)
    }

    @Test("Exercise entry stores raw value")
    func rawValueStorage() {
        let entry = CustomWorkout.CustomExerciseEntry(exerciseType: .deadlift)
        #expect(entry.exerciseType == "deadlift")
    }
}
