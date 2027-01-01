import Foundation
import Vision

/// Represents a detected human body pose with named joint positions.
struct BodyPose: Sendable {

    /// Joint positions keyed by our JointName, in normalized Vision coordinates (0-1, origin bottom-left).
    let joints: [JointName: JointPosition]

    /// Timestamp when this pose was captured.
    let timestamp: TimeInterval

    struct JointPosition: Sendable {
        let point: CGPoint
        let confidence: Float

        var isTracked: Bool { confidence > 0.3 }
    }

    // MARK: - Init from Vision

    init(from observation: VNHumanBodyPoseObservation, timestamp: TimeInterval = CACurrentMediaTime()) {
        var joints: [JointName: JointPosition] = [:]

        let mapping: [(VNHumanBodyPoseObservation.JointName, JointName)] = [
            (.nose, .nose),
            (.neck, .neck),
            (.leftShoulder, .leftShoulder),
            (.rightShoulder, .rightShoulder),
            (.leftElbow, .leftElbow),
            (.rightElbow, .rightElbow),
            (.leftWrist, .leftWrist),
            (.rightWrist, .rightWrist),
            (.leftHip, .leftHip),
            (.rightHip, .rightHip),
            (.leftKnee, .leftKnee),
            (.rightKnee, .rightKnee),
            (.leftAnkle, .leftAnkle),
            (.rightAnkle, .rightAnkle),
            (.root, .root),
        ]

        for (vnJoint, joint) in mapping {
            if let point = try? observation.recognizedPoint(vnJoint), point.confidence > 0.1 {
                joints[joint] = JointPosition(
                    point: CGPoint(x: point.location.x, y: point.location.y),
                    confidence: point.confidence
                )
            }
        }

        self.joints = joints
        self.timestamp = timestamp
    }

    // MARK: - Convenience

    func position(of joint: JointName) -> CGPoint? {
        guard let pos = joints[joint], pos.isTracked else { return nil }
        return pos.point
    }

    func confidence(of joint: JointName) -> Float {
        joints[joint]?.confidence ?? 0
    }

    /// Convert a normalized Vision point to view coordinates (flips Y axis).
    func viewPoint(of joint: JointName, in size: CGSize) -> CGPoint? {
        guard let p = position(of: joint) else { return nil }
        return CGPoint(x: p.x * size.width, y: (1 - p.y) * size.height)
    }

    /// Whether all specified joints are tracked with sufficient confidence.
    func hasAllJoints(_ required: [JointName]) -> Bool {
        required.allSatisfy { position(of: $0) != nil }
    }

    /// The midpoint between two joints.
    func midpoint(_ a: JointName, _ b: JointName) -> CGPoint? {
        guard let pa = position(of: a), let pb = position(of: b) else { return nil }
        return CGPoint(x: (pa.x + pb.x) / 2, y: (pa.y + pb.y) / 2)
    }
}
