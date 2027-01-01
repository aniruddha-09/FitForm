import Testing
import Foundation
@testable import FitForm

@Suite("FormFeedback Tests")
struct FormFeedbackTests {

    @Test("FormScore grade calculation")
    func gradeCalculation() {
        #expect(FormScore(overall: 97, breakdown: [:], issues: []).grade == "A+")
        #expect(FormScore(overall: 93, breakdown: [:], issues: []).grade == "A")
        #expect(FormScore(overall: 90, breakdown: [:], issues: []).grade == "A-")
        #expect(FormScore(overall: 87, breakdown: [:], issues: []).grade == "B+")
        #expect(FormScore(overall: 83, breakdown: [:], issues: []).grade == "B")
        #expect(FormScore(overall: 80, breakdown: [:], issues: []).grade == "B-")
        #expect(FormScore(overall: 77, breakdown: [:], issues: []).grade == "C+")
        #expect(FormScore(overall: 73, breakdown: [:], issues: []).grade == "C")
        #expect(FormScore(overall: 70, breakdown: [:], issues: []).grade == "C-")
        #expect(FormScore(overall: 67, breakdown: [:], issues: []).grade == "D+")
        #expect(FormScore(overall: 63, breakdown: [:], issues: []).grade == "D")
        #expect(FormScore(overall: 50, breakdown: [:], issues: []).grade == "F")
    }

    @Test("Good form threshold")
    func goodFormThreshold() {
        let good = FormScore(overall: 80, breakdown: [:], issues: [])
        let bad = FormScore(overall: 60, breakdown: [:], issues: [])
        #expect(good.isGoodForm)
        #expect(!bad.isGoodForm)
    }

    @Test("Feedback type icons")
    func feedbackIcons() {
        let correction = FormFeedback(type: .correction, message: "test", severity: .moderate)
        let good = FormFeedback(type: .goodForm, message: "test", severity: .info)
        let warning = FormFeedback(type: .warning, message: "test", severity: .critical)

        #expect(correction.systemImage == "exclamationmark.triangle.fill")
        #expect(good.systemImage == "checkmark.circle.fill")
        #expect(warning.systemImage == "xmark.octagon.fill")
    }

    @Test("Feedback spoken text uses message")
    func spokenText() {
        let feedback = FormFeedback(type: .correction, message: "Keep knees behind toes", severity: .moderate)
        #expect(feedback.spokenText == "Keep knees behind toes")
    }
}
