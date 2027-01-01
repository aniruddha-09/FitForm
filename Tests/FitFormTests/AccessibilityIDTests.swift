import Testing
@testable import FitForm

@Suite("AccessibilityIdentifiers")
struct AccessibilityIDTests {

    @Test("Exercise card IDs are unique per exercise")
    func exerciseCardIDs() {
        let id1 = AccessibilityID.ExerciseLibrary.exerciseCard("squat")
        let id2 = AccessibilityID.ExerciseLibrary.exerciseCard("pushup")
        #expect(id1 != id2)
        #expect(id1 == "exercise_card_squat")
    }

    @Test("Filter chip IDs are unique per muscle")
    func filterChipIDs() {
        let id1 = AccessibilityID.ExerciseLibrary.filterChip("Chest")
        let id2 = AccessibilityID.ExerciseLibrary.filterChip("Legs")
        #expect(id1 != id2)
        #expect(id1 == "exercise_filter_Chest")
    }

    @Test("Tab IDs are distinct")
    func tabIDs() {
        let tabs = [
            AccessibilityID.Tabs.workout,
            AccessibilityID.Tabs.history,
            AccessibilityID.Tabs.settings
        ]
        #expect(Set(tabs).count == 3)
    }

    @Test("Workout controls have IDs")
    func workoutControlIDs() {
        #expect(!AccessibilityID.Workout.pauseButton.isEmpty)
        #expect(!AccessibilityID.Workout.resumeButton.isEmpty)
        #expect(!AccessibilityID.Workout.finishButton.isEmpty)
        #expect(!AccessibilityID.Workout.repCounter.isEmpty)
        #expect(!AccessibilityID.Workout.formGrade.isEmpty)
    }

    @Test("Settings toggles have IDs")
    func settingsIDs() {
        #expect(!AccessibilityID.Settings.audioToggle.isEmpty)
        #expect(!AccessibilityID.Settings.hapticToggle.isEmpty)
        #expect(!AccessibilityID.Settings.voiceToggle.isEmpty)
        #expect(!AccessibilityID.Settings.strictnessPicker.isEmpty)
        #expect(!AccessibilityID.Settings.healthKitToggle.isEmpty)
    }
}
