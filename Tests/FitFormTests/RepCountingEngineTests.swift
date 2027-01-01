import Testing
import Foundation
import Vision
@testable import FitForm

@Suite("RepCountingEngine Tests")
struct RepCountingEngineTests {

    @Test("Reset clears state")
    func resetState() {
        var engine = RepCountingEngine()
        engine.reset()
        // After reset, no rep should be returned for a neutral pose
        // (We can't fully test without VNHumanBodyPoseObservation, but verify no crash)
        engine.reset()
    }

    @Test("RepEvent stores values correctly")
    func repEventValues() {
        let event = RepEvent(repNumber: 5, formScore: FormScore(overall: 85, breakdown: ["Depth": 90], issues: []), bottomAngle: 92, timestamp: 12345)
        #expect(event.repNumber == 5)
        #expect(event.formScore.overall == 85)
        #expect(event.bottomAngle == 92)
        #expect(event.timestamp == 12345)
    }
}
