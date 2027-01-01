import Testing
import Foundation
@testable import FitForm

@Suite("ExerciseType Tests")
struct ExerciseTypeTests {

    @Test("All exercises have display names")
    func displayNames() {
        for exercise in ExerciseType.allCases {
            #expect(!exercise.displayName.isEmpty)
        }
    }

    @Test("All exercises have system images")
    func systemImages() {
        for exercise in ExerciseType.allCases {
            #expect(!exercise.systemImage.isEmpty)
        }
    }

    @Test("All exercises have muscle groups")
    func muscleGroups() {
        for exercise in ExerciseType.allCases {
            #expect(!exercise.muscleGroups.isEmpty)
        }
    }

    @Test("All exercises have instructions")
    func instructions() {
        for exercise in ExerciseType.allCases {
            #expect(!exercise.instructions.isEmpty)
        }
    }

    @Test("Plank is timed, not rep-based")
    func plankIsTimed() {
        #expect(!ExerciseType.plank.isRepBased)
        #expect(ExerciseType.plank.defaultHoldDuration > 0)
    }

    @Test("Squat is rep-based")
    func squatIsRepBased() {
        #expect(ExerciseType.squat.isRepBased)
        #expect(ExerciseType.squat.defaultTargetReps > 0)
    }

    @Test("Key joints are non-empty")
    func keyJoints() {
        for exercise in ExerciseType.allCases {
            #expect(!exercise.keyJoints.isEmpty)
        }
    }

    @Test("Exercise count is 10")
    func exerciseCount() {
        #expect(ExerciseType.allCases.count == 10)
    }
}
