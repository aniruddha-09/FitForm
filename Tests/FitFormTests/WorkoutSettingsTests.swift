import Testing
import Foundation
@testable import FitForm

@Suite("WorkoutSettings Tests")
struct WorkoutSettingsTests {

    @Test("Default settings are sensible")
    func defaultSettings() {
        let settings = WorkoutSettings()
        #expect(settings.countdownSeconds == 3)
        #expect(settings.restBetweenSets == 30)
        #expect(settings.audioFeedbackEnabled)
        #expect(settings.hapticFeedbackEnabled)
        #expect(settings.voiceCoachEnabled)
        #expect(settings.showSkeletonOverlay)
        #expect(settings.showFormFeedback)
        #expect(settings.showRepCounter)
        #expect(settings.frameSkipInterval == 2)
        #expect(settings.formStrictnessLevel == .moderate)
    }

    @Test("Form strictness angle tolerances")
    func strictnessTolerances() {
        #expect(WorkoutSettings.FormStrictness.lenient.angleTolerance == 25)
        #expect(WorkoutSettings.FormStrictness.moderate.angleTolerance == 15)
        #expect(WorkoutSettings.FormStrictness.strict.angleTolerance == 10)
    }

    @Test("Form strictness minimum scores")
    func strictnessMinScores() {
        #expect(WorkoutSettings.FormStrictness.lenient.minFormScore == 50)
        #expect(WorkoutSettings.FormStrictness.moderate.minFormScore == 65)
        #expect(WorkoutSettings.FormStrictness.strict.minFormScore == 80)
    }

    @Test("Settings encode/decode roundtrip")
    func codableRoundtrip() throws {
        var original = WorkoutSettings()
        original.countdownSeconds = 5
        original.formStrictnessLevel = .strict
        original.frameSkipInterval = 3

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(WorkoutSettings.self, from: data)

        #expect(decoded.countdownSeconds == 5)
        #expect(decoded.formStrictnessLevel == .strict)
        #expect(decoded.frameSkipInterval == 3)
    }
}
