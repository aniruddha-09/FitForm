import Foundation
import Vision
import os.log

/// Detects human body poses using Apple Vision framework.
final class PoseDetectionService: PoseDetectionServiceProtocol, @unchecked Sendable {

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "PoseDetection")
    private let detectionQueue = DispatchQueue(label: "com.fitform.poseDetection", qos: .userInteractive)

    func detectPose(in pixelBuffer: CVPixelBuffer) async throws -> BodyPose? {
        try await withCheckedThrowingContinuation { continuation in
            detectionQueue.async { [weak self] in
                let request = VNDetectHumanBodyPoseRequest { request, error in
                    if let error {
                        self?.logger.error("Pose detection failed: \(error.localizedDescription)")
                        continuation.resume(throwing: AppError.poseDetectionFailed(error.localizedDescription))
                        return
                    }

                    guard let observations = request.results as? [VNHumanBodyPoseObservation],
                          let best = observations.first
                    else {
                        continuation.resume(returning: nil)
                        return
                    }

                    let pose = BodyPose(from: best)

                    // Require minimum number of tracked joints
                    let trackedCount = pose.joints.values.filter(\.isTracked).count
                    if trackedCount < AppConstants.Pose.minJointsForDetection {
                        self?.logger.debug("Insufficient joints tracked: \(trackedCount)")
                        continuation.resume(returning: nil)
                        return
                    }

                    self?.logger.debug("Pose detected with \(trackedCount) joints")
                    continuation.resume(returning: pose)
                }

                let handler = VNImageRequestHandler(
                    cvPixelBuffer: pixelBuffer,
                    orientation: .right,
                    options: [:]
                )

                do {
                    try handler.perform([request])
                } catch {
                    self?.logger.error("Vision request failed: \(error.localizedDescription)")
                    continuation.resume(throwing: AppError.poseDetectionFailed(error.localizedDescription))
                }
            }
        }
    }
}
