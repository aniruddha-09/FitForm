import Testing
import Foundation
@testable import FitForm

@Suite("PerformanceMetrics Tests")
struct PerformanceMetricsTests {

    @Test("Initial values are zero")
    func initialValues() {
        let metrics = PerformanceMetrics()
        #expect(metrics.currentFPS == 0)
        #expect(metrics.averageFPS == 0)
        #expect(metrics.inferenceTimeMs == 0)
        #expect(metrics.averageInferenceTimeMs == 0)
        #expect(metrics.totalFramesProcessed == 0)
        #expect(metrics.poseConfidence == 0)
    }

    @Test("Recording frames updates counters")
    func recordFrame() {
        let metrics = PerformanceMetrics()
        metrics.recordFrame(inferenceTimeMs: 15, poseConfidence: 0.9)
        #expect(metrics.totalFramesProcessed == 1)
        #expect(metrics.inferenceTimeMs == 15)
        #expect(metrics.poseConfidence == 0.9)
    }

    @Test("Multiple frames compute average")
    func averageInference() {
        let metrics = PerformanceMetrics()
        metrics.recordFrame(inferenceTimeMs: 10, poseConfidence: 0.8)
        metrics.recordFrame(inferenceTimeMs: 20, poseConfidence: 0.9)
        #expect(metrics.totalFramesProcessed == 2)
        #expect(metrics.averageInferenceTimeMs == 15)
    }
}
