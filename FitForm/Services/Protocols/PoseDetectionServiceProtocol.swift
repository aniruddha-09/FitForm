import Foundation
import CoreVideo

/// Abstraction for human body pose detection.
protocol PoseDetectionServiceProtocol: Sendable {
    /// Detect body poses in a pixel buffer.
    func detectPose(in pixelBuffer: CVPixelBuffer) async throws -> BodyPose?
}
