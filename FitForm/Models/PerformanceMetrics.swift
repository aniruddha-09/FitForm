import Foundation
import os.log

/// Tracks real-time performance statistics.
@Observable
final class PerformanceMetrics {

    private(set) var currentFPS: Double = 0
    private(set) var averageFPS: Double = 0
    private(set) var inferenceTimeMs: Double = 0
    private(set) var averageInferenceTimeMs: Double = 0
    private(set) var totalFramesProcessed: Int = 0
    private(set) var poseConfidence: Float = 0

    private var fpsTimestamps: [TimeInterval] = []
    private var inferenceTimes: [Double] = []
    private let windowSize = 30

    // MARK: - Recording

    func recordFrame(inferenceMs: Double, poseConfidence: Float = 0) {
        let now = CACurrentMediaTime()
        totalFramesProcessed += 1
        self.inferenceTimeMs = inferenceMs
        self.poseConfidence = poseConfidence

        // FPS calculation
        fpsTimestamps.append(now)
        if fpsTimestamps.count > windowSize {
            fpsTimestamps.removeFirst(fpsTimestamps.count - windowSize)
        }
        if fpsTimestamps.count >= 2 {
            let elapsed = fpsTimestamps.last! - fpsTimestamps.first!
            currentFPS = elapsed > 0 ? Double(fpsTimestamps.count - 1) / elapsed : 0
        }

        // Inference time averaging
        inferenceTimes.append(inferenceMs)
        if inferenceTimes.count > windowSize {
            inferenceTimes.removeFirst(inferenceTimes.count - windowSize)
        }
        averageInferenceTimeMs = inferenceTimes.reduce(0, +) / Double(inferenceTimes.count)

        // Overall average FPS
        if totalFramesProcessed > 1 {
            let weight = 1.0 / Double(totalFramesProcessed)
            averageFPS = averageFPS * (1 - weight) + currentFPS * weight
        } else {
            averageFPS = currentFPS
        }
    }

    // MARK: - Memory

    var memoryUsageMB: Double {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        return result == KERN_SUCCESS ? Double(info.resident_size) / 1_048_576 : 0
    }

    // MARK: - Reset

    func reset() {
        currentFPS = 0
        averageFPS = 0
        inferenceTimeMs = 0
        averageInferenceTimeMs = 0
        totalFramesProcessed = 0
        poseConfidence = 0
        fpsTimestamps.removeAll()
        inferenceTimes.removeAll()
    }
}
